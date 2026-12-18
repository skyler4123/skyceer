# frozen_string_literal: true

require "rails_helper"

# Full-lifecycle drill: backfill → copy → verify → audit → promote flip →
# (deploy switch simulated) → soak → purge old copies, plus rollback.
RSpec.describe Storage::PromotionService, :active_job, type: :service do
  let!(:company) { create(:company) }
  let!(:folder) { Folder.create!(company: company, name: "Bucket-A") }
  let!(:stored_file) { create_campaign_stored_file(company: company, folder: folder) }
  let(:campaign) { create(:storage_campaign) }
  let(:blob) { stored_file.file.blob }

  before do
    clear_seeded_system_stored_files!
    enable_storage_sync!
  end

  def run_backfill_and_copy!
    campaign.start!
    Storage::CampaignSweeperService.call(campaign)
    campaign.replicas.find_each { |replica| StorageReplicas::SyncJob.perform_now(replica.id) }
  end

  def verify_and_audit!
    campaign.begin_verification!
    Storage::AuditService.call(campaign)
  end

  # Service-level loops (job retry would swallow the first error into a
  # re-enqueue inside the transactional fixture and poison it).
  def promote!
    campaign.begin_promotion!
    Storage::PromotionService.flip_batch(campaign) while campaign.replicas.where(status: :verified, promoted_at: nil).exists?
  end

  def purge!
    Storage::PromotionService.purge_batch(campaign) while campaign.replicas.where(status: :verified).where.not(promoted_at: nil).exists?
    campaign.complete!
  end

  def rollback!
    Storage::PromotionService.flip_back_batch(campaign) while campaign.replicas.where(status: :verified).where.not(promoted_at: nil).exists?
    campaign.replicas.find_each do |replica|
      StorageReplicas::CleanupJob.perform_now(
        campaign_id: campaign.id, replica_id: replica.id,
        provider: campaign.target_service, key: replica.blob_key
      )
    end
    campaign.update!(status: :rolled_back)
  end

  it "flips blob.service_name to the target for verified replicas only" do
    run_backfill_and_copy!
    verify_and_audit!
    promote!

    expect(blob.reload.service_name).to eq("test_backup")
    replica = campaign.replicas.first
    expect(replica.promoted_at).to be_present
    expect(storage_service("test_backup").exist?(blob.key)).to be true
  end

  it "completes the lifecycle: mark promoted after deploy, purge old copies" do
    run_backfill_and_copy!
    verify_and_audit!
    promote!
    allow(StorageCampaign).to receive(:configured_default_service).and_return("test_backup")
    campaign.mark_promoted!

    purge!

    expect(campaign.reload.status_completed?).to be true
    expect(campaign.replicas.first.status_cleaned?).to be true
    expect(storage_service("test").exist?(blob.key)).to be false
    expect(storage_service("test_backup").exist?(blob.key)).to be true
  end

  it "rolls back during the soak: flips back and deletes target copies" do
    run_backfill_and_copy!
    verify_and_audit!
    promote!
    allow(StorageCampaign).to receive(:configured_default_service).and_return("test_backup")
    campaign.mark_promoted!

    rollback!

    expect(campaign.reload.status_rolled_back?).to be true
    expect(blob.reload.service_name).to eq("test")
    expect(storage_service("test_backup").exist?(blob.key)).to be false
    expect(storage_service("test").exist?(blob.key)).to be true
  end

  it "refuses promotion when the audit finds a missing target copy" do
    run_backfill_and_copy!
    storage_service("test_backup").delete(blob.key)
    campaign.begin_verification!

    Storage::AuditService.call(campaign)

    expect(campaign.reload.audit_mismatch_count).to eq(1)
    expect(campaign.replicas.first.status_failed?).to be true
    expect { campaign.begin_promotion! }.to raise_error(StorageCampaign::InvalidTransition)
  end

  it "re-audits cleanly after a mismatched copy is restored and retried" do
    run_backfill_and_copy!
    storage_service("test_backup").delete(blob.key)
    campaign.begin_verification!
    Storage::AuditService.call(campaign)
    expect(campaign.reload.audit_mismatch_count).to eq(1)

    campaign.reset_failed_replicas!
    campaign.replicas.find_each { |replica| StorageReplicas::SyncJob.perform_now(replica.id) }
    expect(Storage::AuditService.call(campaign)).to eq(0)

    expect(campaign.reload.audit_mismatch_count).to eq(0)
    expect(campaign.replicas.first.status_verified?).to be true
    campaign.begin_promotion!
    expect(campaign.reload.status_promoting?).to be true
  end

  it "passes a clean audit when target copies exist (incl. checksum sample)" do
    run_backfill_and_copy!
    campaign.begin_verification!

    expect(Storage::AuditService.call(campaign)).to eq(0)
    expect(campaign.reload.audited_at).to be_present
    expect(campaign.audit_checked_count).to eq(1)
  end
end
