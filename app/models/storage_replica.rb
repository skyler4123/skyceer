# frozen_string_literal: true

# StorageReplica — Atomic purpose: the copy state of one StoredFile original
# in one StorageCampaign (pending → copying → verified / failed → cleaned).
#
# Why it exists: campaign progress, retries, the audit, and the promotion
# gate need per-file state that lives only for the campaign's duration — the
# provider a file reads from is already on its blob (service_name), so this
# table deliberately stores no provider names beyond the campaign's target.
# How it works: created by the sweeper (pre-existing files) or by StoredFile's
# after_commit hook (new files during dual-write); claimed atomically by the
# copy job; promoted_at marks the blob.service_name flip; cleaned marks the
# losing copy deleted. blob_key/byte_size/checksum are snapshots so jobs can
# finish cleanup after the StoredFile row is gone (FK cascades on destroy).
# Main associations: belongs_to :campaign, belongs_to :stored_file (optional —
# the row can outlive its file until cleanup jobs run).
class StorageReplica < ApplicationRecord
  # --- Attributes ---
  attribute :permission_resource_name, :string, default: "StorageReplica"
  attribute :attempts, :integer, default: 0

  # --- Enums ---
  enum :lifecycle_status, LIFECYCLE_STATUS, prefix: true
  enum :status, STORAGE_REPLICA_STATUS, prefix: true, default: :pending

  # --- Associations ---
  belongs_to :campaign, class_name: "StorageCampaign", inverse_of: :replicas
  belongs_to :stored_file, optional: true

  # --- Scopes ---
  scope :due, -> {
    where(status: STORAGE_REPLICA_STATUS[:pending])
      .or(where(status: STORAGE_REPLICA_STATUS[:failed])
            .where(attempts: ...STORAGE_SYNC_MAX_ATTEMPTS)
            .where("last_attempt_at IS NULL OR last_attempt_at < ?", STORAGE_SYNC_RETRY_BACKOFF_MINUTES.minutes.ago))
  }

  # --- Validations ---
  validates :blob_key, presence: true
  validates :stored_file_id, uniqueness: { scope: :campaign_id }

  # Atomic claim: only one worker may copy a replica at a time, however many
  # times it was enqueued (hook + sweeper + retry can all enqueue it).
  def claim!
    now = Time.current
    claimed = self.class
                .where(id: id, status: [ STORAGE_REPLICA_STATUS[:pending], STORAGE_REPLICA_STATUS[:failed] ])
                .update_all([ "status = ?, attempts = attempts + 1, last_attempt_at = ?, updated_at = ?",
                              STORAGE_REPLICA_STATUS[:copying], now, now ]) == 1
    reload if claimed
    claimed
  end

  def release_claim!
    update!(status: :pending) if status_copying?
  end

  def mark_verified!
    update!(status: :verified, verified_at: Time.current, last_error: nil)
  end

  def mark_failed!(error)
    update!(status: :failed, last_error: self.class.error_summary(error))
  end

  def mark_obsolete!
    update!(status: :obsolete)
  end

  def mark_cleaned!
    update!(status: :cleaned, cleaned_at: Time.current)
  end

  # Error text is shown to platform staff on the admin page; keep it to the
  # class + truncated message (keys/endpoints can appear in SDK messages,
  # filenames/content never do — the copy path never sees them).
  def self.error_summary(error)
    "#{error.class}: #{error.message}".truncate(500)
  rescue StandardError
    "unknown error"
  end
end
