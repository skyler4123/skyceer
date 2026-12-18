# frozen_string_literal: true

require "rails_helper"

RSpec.describe Storage::CampaignSweeperService, :active_job, type: :service do
  let!(:company) { create(:company) }
  let!(:folder) { Folder.create!(company: company, name: "Bucket-A") }
  let(:campaign) { create(:storage_campaign, :backfilling) }

  before do
    clear_seeded_system_stored_files!
    enable_storage_sync!
  end

  it "registers replicas for pre-existing source files and enqueues their copies" do
    stored_file = create_campaign_stored_file(company: company, folder: folder)

    expect { described_class.call(campaign) }
      .to have_enqueued_job(StorageReplicas::SyncJob).once

    replica = campaign.replicas.find_by(stored_file: stored_file)
    expect(replica).to be_present
    expect(replica.blob_key).to eq(stored_file.file.blob.key)
    expect(replica.byte_size).to eq(stored_file.file.blob.byte_size)
    expect(campaign.reload.last_swept_stored_file_id).to eq(stored_file.id)
  end

  it "is idempotent on a second tick (no duplicate replicas)" do
    create_campaign_stored_file(company: company, folder: folder)
    described_class.call(campaign)

    expect { described_class.call(campaign) }.not_to change(StorageReplica, :count)
  end

  it "respects the per-tick byte budget" do
    first = create_campaign_stored_file(company: company, folder: folder, name: "a.pdf")
    create_campaign_stored_file(company: company, folder: folder, name: "b.pdf")
    stub_const("STORAGE_SYNC_BATCH_BYTES", first.file_size)

    described_class.call(campaign)

    expect(StorageReplicas::SyncJob).to have_been_enqueued.once
  end

  it "enqueues nothing while the deployment switch is disabled" do
    stub_const("SYNC_TARGET_STORAGE_ENABLE", false)
    create_campaign_stored_file(company: company, folder: folder)

    expect { described_class.call(campaign) }.not_to have_enqueued_job(StorageReplicas::SyncJob)
    expect(campaign.replicas.count).to eq(0)
  end

  it "enqueues nothing while paused" do
    create_campaign_stored_file(company: company, folder: folder)
    campaign.update!(paused_at: Time.current)

    expect { described_class.call(campaign) }.not_to have_enqueued_job(StorageReplicas::SyncJob)
    expect(campaign.replicas.count).to eq(0)
  end

  it "resets stale copying replicas to pending" do
    stored_file = create_campaign_stored_file(company: company, folder: folder)
    replica = build_campaign_replica(campaign: campaign, stored_file: stored_file, status: :copying)
    replica.update!(attempts: 1, last_attempt_at: 2.hours.ago)

    described_class.call(campaign)

    expect(replica.reload.status_pending?).to be true
  end

  it "enqueues due retries while verifying without registering new replicas" do
    first = create_campaign_stored_file(company: company, folder: folder, name: "a.pdf")
    create_campaign_stored_file(company: company, folder: folder, name: "b.pdf")
    campaign.update!(status: :verifying)
    replica = build_campaign_replica(campaign: campaign, stored_file: first, status: :failed)
    replica.update!(attempts: 1, last_attempt_at: 1.hour.ago)

    expect { described_class.call(campaign) }
      .to have_enqueued_job(StorageReplicas::SyncJob).with(replica.id).once
    expect(campaign.replicas.count).to eq(1)
  end

  it "registers files created after the sweep cursor via the anti-join on later ticks" do
    first = create_campaign_stored_file(company: company, folder: folder, name: "a.pdf")
    described_class.call(campaign)
    second = create_campaign_stored_file(company: company, folder: folder, name: "b.pdf")

    described_class.call(campaign)

    expect(campaign.replicas.pluck(:stored_file_id)).to contain_exactly(first.id, second.id)
  end
end

RSpec.describe "StoredFile dual-write hook", :active_job, type: :model do
  before { enable_storage_sync! }

  let!(:company) { create(:company) }
  let!(:folder) { Folder.create!(company: company, name: "Bucket-A") }

  it "creates a pending replica and enqueues a copy for files created during a campaign" do
    campaign = create(:storage_campaign, :backfilling)

    stored_file = nil
    expect {
      stored_file = create_campaign_stored_file(company: company, folder: folder)
    }.to have_enqueued_job(StorageReplicas::SyncJob).once

    replica = campaign.replicas.find_by(stored_file: stored_file)
    expect(replica).to be_present
    expect(replica.status_pending?).to be true
  end

  it "creates no replica while the deployment switch is disabled" do
    stub_const("SYNC_TARGET_STORAGE_ENABLE", false)
    create(:storage_campaign, :backfilling)

    expect {
      create_campaign_stored_file(company: company, folder: folder)
    }.not_to change(StorageReplica, :count)
  end

  it "creates no replica when no campaign is active" do
    stored_file = nil
    expect {
      stored_file = create_campaign_stored_file(company: company, folder: folder)
    }.not_to change(StorageReplica, :count)
    expect(stored_file).to be_persisted
  end

  it "enqueues target cleanup when a file with a verified copy is destroyed" do
    campaign = create(:storage_campaign, :backfilling)
    stored_file = create_campaign_stored_file(company: company, folder: folder)
    replica = campaign.replicas.find_by!(stored_file: stored_file) # created by the dual-write hook
    replica.update!(status: :verified)

    expect { stored_file.destroy! }.to have_enqueued_job(StorageReplicas::CleanupJob)

    cleanup = ActiveJob::Base.queue_adapter.enqueued_jobs.select { |job| job[:job] == StorageReplicas::CleanupJob }.last
    args = cleanup[:args].grep(Hash).first.stringify_keys
    expect(args).to include("provider" => "test_backup", "key" => replica.blob_key)
  end
end
