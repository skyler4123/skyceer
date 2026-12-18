# frozen_string_literal: true

module StorageReplicas
  # Deletes one object (by captured key + provider) from a storage service
  # and marks its replica cleaned. Arguments are primitives on purpose: the
  # StoredFile and the replica row may both be gone by the time this runs.
  class CleanupJob < ApplicationJob
    queue_as STORAGE_SYNC_QUEUE
    queue_with_priority JOB_PRIORITIES[:high]

    retry_on StandardError, attempts: STORAGE_SYNC_MAX_ATTEMPTS, wait: :polynomially_longer

    def perform(campaign_id:, replica_id:, provider:, key:)
      service = ActiveStorage::Blob.services.fetch(provider)
      service.delete(key)

      replica = StorageReplica.find_by(id: replica_id)
      replica&.mark_cleaned! if replica.present? && !replica.status_cleaned?
      campaign = StorageCampaign.find_by(id: campaign_id)
      campaign&.complete! if campaign.present?
    end
  end
end
