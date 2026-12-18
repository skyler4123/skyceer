# frozen_string_literal: true

require "rails_helper"

RSpec.describe StorageCampaign, type: :model do
  let!(:company) { create(:company) }
  let!(:folder) { Folder.create!(company: company, name: "Bucket-A") }

  before do
    clear_seeded_system_stored_files!
    enable_storage_sync!
  end

  def create_stored_file(name: "contract.pdf")
    stored_file = StoredFile.new(company: company, folder: folder, name: name)
    stored_file.file.attach(
      io: Rails.root.join("faker/files/Untitled spreadsheet - Sheet1.pdf").open,
      filename: name, content_type: "application/pdf"
    )
    stored_file.save!
    stored_file
  end

  def build_replica(campaign:, stored_file:, status: :verified)
    campaign.replicas.create!(
      stored_file: stored_file, blob_key: stored_file.file.blob.key,
      byte_size: stored_file.file.blob.byte_size, checksum: stored_file.file.blob.checksum,
      status: status
    )
  end

  describe "validations" do
    it "creates a pending campaign between defined services" do
      campaign = create(:storage_campaign)

      expect(campaign).to be_persisted
      expect(campaign.status_pending?).to be true
    end

    it "rejects an unknown service" do
      campaign = build(:storage_campaign, target_service: "not_a_service")

      expect(campaign).not_to be_valid
      expect(campaign.errors[:base].join).to include("not_a_service")
    end

    it "rejects identical source and target" do
      campaign = build(:storage_campaign, source_service: "test", target_service: "test")

      expect(campaign).not_to be_valid
      expect(campaign.errors[:target_service]).to be_present
    end

    it "rejects a second active campaign" do
      create(:storage_campaign, :backfilling)
      campaign = build(:storage_campaign)

      expect(campaign).not_to be_valid
      expect(campaign.errors[:base].join).to include("already active")
    end
  end

  describe "#start!" do
    it "snapshots source totals and moves to backfilling" do
      stored_file = create_stored_file
      campaign = create(:storage_campaign)

      campaign.start!

      expect(campaign.reload.status_backfilling?).to be true
      expect(campaign.snapshot_total_files).to eq(1)
      expect(campaign.snapshot_total_bytes).to eq(stored_file.file_size)
      expect(campaign.started_at).to be_present
    end

    it "fails when the deployment switch is disabled" do
      stub_const("SYNC_TARGET_STORAGE_ENABLE", false)
      campaign = create(:storage_campaign)

      expect { campaign.start! }.to raise_error(StorageCampaign::InvalidTransition, /deployment switch is off/)
      expect(campaign.reload.status_pending?).to be true
    end

    it "fails when the deployment target differs from the campaign target" do
      stub_const("TARGET_STORAGE", "local")
      campaign = create(:storage_campaign)

      expect { campaign.start! }.to raise_error(StorageCampaign::InvalidTransition, /TARGET_STORAGE=test_backup/)
      expect(campaign.reload.status_pending?).to be true
    end

    it "fails when the source is not the configured default service" do
      campaign = create(:storage_campaign, source_service: "local", target_service: "test_backup")

      expect { campaign.start! }.to raise_error(StorageCampaign::InvalidTransition, /not the configured default/)
      expect(campaign.reload.status_pending?).to be true
    end
  end

  describe "#begin_verification!" do
    it "moves to verifying when no replica is unfinished" do
      stored_file = create_stored_file
      campaign = create(:storage_campaign, :backfilling)
      build_replica(campaign: campaign, stored_file: stored_file)

      campaign.begin_verification!

      expect(campaign.reload.status_verifying?).to be true
      expect(campaign.audit_checked_count).to eq(0)
    end

    it "fails while a replica is pending and creates no transition" do
      stored_file = create_stored_file
      campaign = create(:storage_campaign, :backfilling)
      build_replica(campaign: campaign, stored_file: stored_file, status: :pending)

      expect { campaign.begin_verification! }.to raise_error(StorageCampaign::InvalidTransition, /pending/)
      expect(campaign.reload.status_backfilling?).to be true
    end

    it "fails while a replica is failed" do
      stored_file = create_stored_file
      campaign = create(:storage_campaign, :backfilling)
      build_replica(campaign: campaign, stored_file: stored_file, status: :failed)

      expect { campaign.begin_verification! }.to raise_error(StorageCampaign::InvalidTransition, /failed/)
      expect(campaign.reload.status_backfilling?).to be true
    end
  end

  describe "#begin_promotion!" do
    it "fails without a completed audit" do
      campaign = create(:storage_campaign, status: :verifying)

      expect { campaign.begin_promotion! }.to raise_error(StorageCampaign::InvalidTransition, /audit has not run/)
      expect(campaign.reload.status_verifying?).to be true
    end

    it "fails with audit mismatches" do
      campaign = create(:storage_campaign, status: :verifying, audited_at: Time.current, audit_mismatch_count: 2)

      expect { campaign.begin_promotion! }.to raise_error(StorageCampaign::InvalidTransition, /mismatches/)
      expect(campaign.reload.status_verifying?).to be true
    end

    it "moves to promoting after a clean audit" do
      campaign = create(:storage_campaign, status: :verifying, audited_at: Time.current)

      campaign.begin_promotion!

      expect(campaign.reload.status_promoting?).to be true
    end
  end

  describe "#mark_promoted!" do
    it "fails when the deploy has not switched the default service yet" do
      campaign = create(:storage_campaign, status: :promoting)

      expect { campaign.mark_promoted! }.to raise_error(StorageCampaign::InvalidTransition, /deploy first/)
      expect(campaign.reload.status_promoting?).to be true
    end
  end

  describe "pause/resume" do
    it "pauses and resumes a backfilling campaign" do
      campaign = create(:storage_campaign, :backfilling)

      campaign.pause!
      expect(campaign.reload.paused?).to be true

      campaign.resume!
      expect(campaign.reload.paused?).to be false
    end

    it "fails to resume when not paused" do
      campaign = create(:storage_campaign, :backfilling)

      expect { campaign.resume! }.to raise_error(StorageCampaign::InvalidTransition, /not paused/)
    end
  end

  describe "#reset_failed_replicas!" do
    it "returns failed replicas to pending and keeps attempts" do
      stored_file = create_stored_file
      campaign = create(:storage_campaign, :backfilling)
      replica = build_replica(campaign: campaign, stored_file: stored_file, status: :failed)
      replica.update!(attempts: 3, last_error: "boom")

      expect(campaign.reset_failed_replicas!).to eq(1)
      expect(replica.reload.status_pending?).to be true
      expect(replica.attempts).to eq(3)
    end
  end

  describe "progress" do
    it "counts verified replicas toward file and byte progress" do
      stored_file = create_stored_file
      campaign = create(:storage_campaign, :backfilling,
                        snapshot_total_files: 2, snapshot_total_bytes: stored_file.file_size * 2)
      build_replica(campaign: campaign, stored_file: stored_file)

      expect(campaign.copied_files).to eq(1)
      expect(campaign.progress_files_percent).to eq(50.0)
      expect(campaign.progress_bytes_percent).to eq(50.0)
      expect(campaign.replica_counts[:verified]).to eq(1)
      expect(campaign.replica_counts[:pending]).to eq(0)
    end
  end
end

RSpec.describe StorageReplica, type: :model do
  let!(:company) { create(:company) }
  let!(:folder) { Folder.create!(company: company, name: "Bucket-A") }

  before { clear_seeded_system_stored_files! }
  let(:campaign) { create(:storage_campaign, :backfilling) }
  let!(:stored_file) do
    record = StoredFile.new(company: company, folder: folder, name: "contract.pdf")
    record.file.attach(
      io: Rails.root.join("faker/files/Untitled spreadsheet - Sheet1.pdf").open,
      filename: "contract.pdf", content_type: "application/pdf"
    )
    record.save!
    record
  end
  let!(:replica) do
    campaign.replicas.create!(
      stored_file: stored_file, blob_key: stored_file.file.blob.key,
      byte_size: stored_file.file.blob.byte_size, checksum: stored_file.file.blob.checksum
    )
  end

  describe "#claim!" do
    it "claims a pending replica and increments attempts" do
      expect(replica.claim!).to be true
      expect(replica.reload.status_copying?).to be true
      expect(replica.attempts).to eq(1)
      expect(replica.last_attempt_at).to be_present
    end

    it "refuses a second claim while copying" do
      replica.claim!

      expect(replica.claim!).to be false
      expect(replica.reload.attempts).to eq(1)
    end

    it "refuses to claim a verified replica" do
      replica.update!(status: :verified)

      expect(replica.claim!).to be false
      expect(replica.reload.status_verified?).to be true
    end
  end

  describe "#mark_failed!" do
    it "stores a truncated class-and-message summary" do
      replica.claim!
      replica.mark_failed!(RuntimeError.new("x" * 600))

      expect(replica.reload.status_failed?).to be true
      expect(replica.last_error).to include("RuntimeError")
      expect(replica.last_error.length).to be <= 500
    end
  end

  describe "uniqueness" do
    it "rejects a duplicate replica for the same campaign and file" do
      duplicate = campaign.replicas.build(stored_file: stored_file, blob_key: "other")

      expect(duplicate).not_to be_valid
      expect(duplicate.errors[:stored_file_id]).to be_present
    end
  end
end
