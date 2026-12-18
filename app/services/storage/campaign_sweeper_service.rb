# frozen_string_literal: true

# Storage::CampaignSweeperService — one throttled tick of campaign work:
# register replicas for pre-existing source files, then enqueue due copy
# jobs within the per-tick count/byte budget.
#
# Why it exists: speed control for a campaign lives here, not in sleeps
# inside copy jobs (which would occupy worker threads) or a huge one-off
# enqueue. A 10TB backfill is paced by STORAGE_SYNC_BATCH_BYTES per 5-minute
# tick (config/recurring.yml) and can be paused instantly from the campaign
# row. The cursor (campaign.last_swept_stored_file_id) makes registration
# resumable across deploys/crashes; re-running a tick is idempotent thanks
# to the unique replica index and the atomic claim in the copy job.
module Storage
  class CampaignSweeperService
    def self.call(campaign)
      new(campaign).call
    end

    def initialize(campaign)
      @campaign = campaign
    end

    def call
      return 0 unless campaign.status_backfilling? || campaign.status_verifying?
      return 0 if campaign.paused?
      return 0 unless campaign.sync_enabled_for_target?

      reset_stale_copying
      # Registration is backfill-only; in verifying the sweeper only retries
      # due (pending/retry-due failed) replicas so an audit mismatch can be
      # re-copied and re-audited without going back to backfilling.
      register_missing_replicas if campaign.status_backfilling?
      enqueue_due_jobs
    end

    private

    attr_reader :campaign

    # Workers killed mid-copy (deploy, OOM) leave replicas in copying;
    # after the stale window they go back to pending for the next tick.
    def reset_stale_copying
      campaign.replicas
              .where(status: :copying)
              .where(last_attempt_at: ...STORAGE_SYNC_STALE_COPYING_MINUTES.minutes.ago)
              .update_all(status: STORAGE_REPLICA_STATUS[:pending], updated_at: Time.current)
    end

    def register_missing_replicas
      rows = missing_source_rows
      rows.each do |stored_file_id, blob_key, byte_size, checksum|
        StorageReplica.find_or_create_by!(campaign_id: campaign.id, stored_file_id: stored_file_id) do |replica|
          replica.blob_key = blob_key
          replica.byte_size = byte_size
          replica.checksum = checksum
        end
      rescue ActiveRecord::RecordNotUnique
        next
      end
      campaign.update!(last_swept_stored_file_id: rows.last[0]) if rows.present?
      rows.size
    end

    # Pre-existing source blobs not yet registered, in StoredFile id order
    # after the cursor. New files created during the campaign are registered
    # by StoredFile's after_commit hook and excluded here by the anti-join.
    def missing_source_rows
      scope = StoredFile.joins(file_attachment: :blob)
                        .where(active_storage_blobs: { service_name: campaign.source_service })
                        .where.not(id: campaign.replicas.select(:stored_file_id))
      scope = scope.where("stored_files.id > ?", campaign.last_swept_stored_file_id) if campaign.last_swept_stored_file_id.present?
      scope.order("stored_files.id").limit(STORAGE_SYNC_BATCH_COUNT)
           .pluck(Arel.sql("stored_files.id, active_storage_blobs.key, active_storage_blobs.byte_size, active_storage_blobs.checksum"))
    end

    # Enqueue pending (then retry-due failed) replicas until the per-tick
    # count or byte budget is spent; always enqueue at least one so a single
    # oversize file cannot deadlock the queue.
    def enqueue_due_jobs
      enqueued = 0
      bytes = 0
      campaign.replicas.due.order(:id).find_each do |replica|
        break if enqueued >= STORAGE_SYNC_BATCH_COUNT
        break if enqueued.positive? && bytes + replica.byte_size > STORAGE_SYNC_BATCH_BYTES

        StorageReplicas::SyncJob.perform_later(replica.id)
        enqueued += 1
        bytes += replica.byte_size
      end
      enqueued
    end
  end
end
