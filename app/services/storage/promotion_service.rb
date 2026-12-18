# frozen_string_literal: true

# Storage::PromotionService — batched, resumable provider promotion and its
# inverses (rollback flip-back, old-copy purge).
#
# Why it exists: promotion is a per-blob service_name flip over possibly
# millions of rows. It must be resumable (promoted_at marks progress),
# verified-only (a replica flips only after its target copy verified), and
# reversible during the soak. Variants are untouched: with
# track_variants off they follow their parent blob's service and regenerate
# on the target. See docs/STORAGE.md §10.
module Storage
  class PromotionService
    def self.flip_batch(campaign)
      new(campaign).flip_batch
    end

    def self.flip_back_batch(campaign)
      new(campaign).flip_back_batch
    end

    def self.purge_batch(campaign)
      new(campaign).purge_batch
    end

    def initialize(campaign)
      @campaign = campaign
    end

    # Flip one batch of verified replicas to the target. update_all bypasses
    # Blob validations deliberately: the target service is validated when the
    # campaign is created and boots with the app, and per-row validation over
    # a million rows would also fire callbacks we must not run mid-flip.
    def flip_batch
      replicas = campaign.replicas.where(status: :verified, promoted_at: nil).order(:id).limit(STORAGE_SYNC_BATCH_COUNT)
      return false if replicas.empty?

      flip(replicas, campaign.target_service)
      replicas.exists?
    end

    # Rollback (soaking only): flip promoted replicas back to the source and
    # enqueue deletion of their now-redundant target copies. Files created
    # during the soak have no replica/promotion mark and stay on the target,
    # which remains readable because its service definition is kept.
    def flip_back_batch
      replicas = campaign.replicas.where(status: :verified).where.not(promoted_at: nil)
                         .order(:id).limit(STORAGE_SYNC_BATCH_COUNT)
      return false if replicas.empty?

      flip(replicas, campaign.source_service, promoted_at: nil)
      replicas.each do |replica|
        StorageReplicas::CleanupJob.perform_later(
          campaign_id: campaign.id, replica_id: replica.id,
          provider: campaign.target_service, key: replica.blob_key
        )
      end
      replicas.exists?
    end

    # Delete old-provider copies of promoted replicas, one at a time so a
    # failure mid-batch cannot mark undeleted copies cleaned.
    def purge_batch
      replicas = campaign.replicas.where(status: :verified).where.not(promoted_at: nil)
                         .order(:id).limit(STORAGE_SYNC_BATCH_COUNT)
      return false if replicas.empty?

      source = service_for(campaign.source_service)
      replicas.each do |replica|
        source.delete(replica.blob_key)
        replica.mark_cleaned!
      end
      replicas.exists?
    end

    private

    attr_reader :campaign

    def flip(replicas, service_name, promoted_at: Time.current)
      blob_ids = replicas.includes(stored_file: { file_attachment: :blob })
                         .filter_map { |replica| replica.stored_file&.file&.blob&.id }
      if blob_ids.present?
        # active_storage_blobs has no updated_at column (created_at only).
        ActiveStorage::Blob.where(id: blob_ids)
                           .update_all(service_name: service_name)
      end
      replicas.update_all(promoted_at: promoted_at, updated_at: Time.current)
    end

    def service_for(name)
      ActiveStorage::Blob.services.fetch(name)
    end
  end
end
