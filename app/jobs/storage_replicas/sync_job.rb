# frozen_string_literal: true

module StorageReplicas
  # Copies one replica to the campaign target (see Storage::ReplicaSyncService).
  # Retries transient failures with backoff; a missing source object is
  # discarded immediately (retrying cannot undeleted data); exhausted retries
  # land the replica in failed with the sanitized error for the admin page.
  class SyncJob < ApplicationJob
    queue_as STORAGE_SYNC_QUEUE
    queue_with_priority JOB_PRIORITIES[:low]

    discard_on ActiveStorage::FileNotFoundError do |job, error|
      mark_failed(job.arguments.first, error)
    end

    retry_on StandardError, attempts: STORAGE_SYNC_MAX_ATTEMPTS, wait: :polynomially_longer

    discard_on StandardError do |job, error|
      mark_failed(job.arguments.first, error)
    end

    def self.mark_failed(replica_id, error)
      replica = StorageReplica.find_by(id: replica_id)
      replica&.mark_failed!(error)
    end

    def perform(replica_id)
      replica = StorageReplica.find_by(id: replica_id)
      return if replica.blank?

      Storage::ReplicaSyncService.call(replica)
    end
  end
end
