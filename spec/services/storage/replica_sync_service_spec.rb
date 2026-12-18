# frozen_string_literal: true

require "rails_helper"

RSpec.describe Storage::ReplicaSyncService, :active_job, type: :service do
  before { enable_storage_sync! }

  let!(:company) { create(:company) }
  let!(:folder) { Folder.create!(company: company, name: "Bucket-A") }
  let(:campaign) { create(:storage_campaign, :backfilling) }
  let!(:stored_file) { create_campaign_stored_file(company: company, folder: folder) }
  let!(:replica) { build_campaign_replica(campaign: campaign, stored_file: stored_file) }
  let(:blob) { stored_file.file.blob }
  let(:target) { storage_service("test_backup") }

  it "copies the original to the target service and marks the replica verified" do
    expect(described_class.call(replica)).to eq(:verified)

    expect(replica.reload.status_verified?).to be true
    expect(replica.verified_at).to be_present
    expect(target.exist?(blob.key)).to be true
    expect(target.download(blob.key)).to eq(storage_service("test").download(blob.key))
  end

  it "is invalidated for a second run once verified (no double copy)" do
    described_class.call(replica)

    expect(described_class.call(replica.reload)).to eq(:skipped)
    expect(replica.attempts).to eq(1)
  end

  it "verifies without re-uploading when the target copy already exists" do
    blob.open { |io| target.upload(blob.key, io, checksum: blob.checksum) }

    expect(described_class.call(replica)).to eq(:verified)
    expect(replica.reload.attempts).to eq(1)
  end

  it "fails the replica when the source object is missing" do
    storage_service("test").delete(blob.key)

    expect { described_class.call(replica) }.to raise_error(ActiveStorage::FileNotFoundError)
    expect(replica.reload.status_copying?).to be true # job discard marks failed
  end

  it "skips and releases the claim while the deployment switch is disabled" do
    stub_const("SYNC_TARGET_STORAGE_ENABLE", false)

    expect(described_class.call(replica)).to eq(:skipped)
    expect(replica.reload.status_pending?).to be true
    expect(target.exist?(blob.key)).to be false
  end

  it "skips and releases the claim while the campaign is paused" do
    campaign.update!(paused_at: Time.current)

    expect(described_class.call(replica)).to eq(:skipped)
    expect(replica.reload.status_pending?).to be true
    expect(target.exist?(blob.key)).to be false
  end

  it "leaves no target copy when the replica row is already gone (deleted mid-flight)" do
    replica_id = replica.id
    stored_file.destroy! # cascade removes the replica; the hook enqueues cleanup

    expect { StorageReplicas::SyncJob.perform_now(replica_id) }.not_to raise_error
    expect(target.exist?(blob.key)).to be false
  end
end

RSpec.describe StorageReplicas::SyncJob, :active_job, type: :job do
  before { enable_storage_sync! }

  let!(:company) { create(:company) }
  let!(:folder) { Folder.create!(company: company, name: "Bucket-A") }
  let(:campaign) { create(:storage_campaign, :backfilling) }
  let!(:stored_file) { create_campaign_stored_file(company: company, folder: folder) }
  let!(:replica) { build_campaign_replica(campaign: campaign, stored_file: stored_file) }

  it "copies through the job and verifies the replica" do
    described_class.perform_now(replica.id)

    expect(replica.reload.status_verified?).to be true
  end

  it "marks the replica failed without retries when the source object is missing" do
    storage_service("test").delete(stored_file.file.blob.key)

    expect { described_class.perform_now(replica.id) }.not_to raise_error
    expect(replica.reload.status_failed?).to be true
    expect(replica.last_error).to include("FileNotFoundError")
  end
end
