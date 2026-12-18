# frozen_string_literal: true

# StorageCampaign — Atomic purpose: one storage-provider migration, from
# source_service to target_service, worked by throttled background batches.
#
# Why it exists: provider choice is deployment config
# (config.active_storage.service + blob.service_name per file), so moving
# providers needs a tracked, resumable, promotable copy process — not a
# one-off script nobody can observe or roll back. See docs/STORAGE.md §10.
# How it works: start! snapshots totals and turns dual-write on (new
# StoredFiles get a pending StorageReplica via StoredFile callbacks); the
# sweeper enqueues copy jobs in byte-budgeted batches; begin_verification!
# requires zero pending/copying/failed; the audit probes every verified copy;
# begin_promotion! requires a clean audit; Storage::PromotionService flips
# blob.service_name in batches; mark_promoted! (after the deploy that switches
# config.active_storage.service) opens the rollback soak; purge of the old
# copies completes the campaign. Cancel/rollback clean up target copies.
# Main associations: has_many :replicas (StorageReplica ledger rows).
class StorageCampaign < ApplicationRecord
  class InvalidTransition < StandardError; end

  # --- Attributes ---
  attribute :permission_resource_name, :string, default: "StorageCampaign"

  # --- Enums ---
  enum :lifecycle_status, LIFECYCLE_STATUS, prefix: true
  enum :status, STORAGE_CAMPAIGN_STATUS, prefix: true, default: :pending

  # --- Associations ---
  has_many :replicas, class_name: "StorageReplica", foreign_key: :campaign_id,
           dependent: :destroy, inverse_of: :campaign

  # --- Scopes ---
  scope :active, -> { where(status: STORAGE_CAMPAIGN_ACTIVE_STATUSES) }
  scope :sync_active, -> { where(status: STORAGE_CAMPAIGN_SYNC_STATUSES) }

  # --- Validations ---
  validates :source_service, :target_service, presence: true,
            format: { with: /\A[a-z][a-z0-9_]*\z/ }
  validate :services_distinct
  validate :services_configured
  validate :single_active_campaign

  def self.active_campaign
    active.order(created_at: :desc).first
  end

  def self.sync_active_campaign
    sync_active.order(created_at: :desc).first
  end

  def self.configured_default_service
    Rails.application.config.active_storage.service.to_s
  end

  def sync_active?
    STORAGE_CAMPAIGN_SYNC_STATUSES.include?(status.to_sym)
  end

  def active?
    STORAGE_CAMPAIGN_ACTIVE_STATUSES.include?(status.to_sym)
  end

  def paused?
    paused_at.present?
  end

  # Deployment switch (SYNC_TARGET_STORAGE_ENABLE / TARGET_STORAGE env,
  # constants.rb): copying is allowed only when the deployment enables it
  # and names this campaign's target. Read at call time so tests can stub
  # the constants; in production the values are fixed at boot.
  def sync_enabled_for_target?
    SYNC_TARGET_STORAGE_ENABLE == true && TARGET_STORAGE.to_s == target_service.to_s
  end

  # pending → backfilling: snapshot totals, turn dual-write on. The source
  # must be the running default service, otherwise the campaign would copy
  # files that new uploads are not being written to.
  def start!
    with_lock do
      raise InvalidTransition, "campaign is #{status}, expected pending" unless status_pending?
      unless source_service == self.class.configured_default_service
        raise InvalidTransition,
              "source_service #{source_service} is not the configured default " \
              "#{self.class.configured_default_service}"
      end
      unless sync_enabled_for_target?
        raise InvalidTransition,
              "deployment switch is off or targets #{TARGET_STORAGE.inspect}; " \
              "set SYNC_TARGET_STORAGE_ENABLE=true and TARGET_STORAGE=#{target_service} " \
              "in constants_<env>.rb, then restart web+job processes"
      end

      totals = source_totals
      update!(status: :backfilling, started_at: Time.current,
              snapshot_total_files: totals[0], snapshot_total_bytes: totals[1])
    end
  end

  def pause!
    with_lock do
      unless %w[backfilling verifying].include?(status)
        raise InvalidTransition, "cannot pause a #{status} campaign"
      end

      update!(paused_at: Time.current) if paused_at.blank?
    end
  end

  def resume!
    with_lock do
      raise InvalidTransition, "campaign is not paused" if paused_at.blank?

      update!(paused_at: nil)
    end
  end

  # backfilling → verifying: only once nothing is left to copy.
  def begin_verification!
    with_lock do
      raise InvalidTransition, "campaign is #{status}, expected backfilling" unless status_backfilling?

      counts = replica_counts
      blocking = counts[:pending].to_i + counts[:copying].to_i + counts[:failed].to_i
      if blocking.positive?
        raise InvalidTransition,
              "cannot verify yet: #{counts[:pending]} pending, #{counts[:copying]} copying, #{counts[:failed]} failed"
      end

      update!(status: :verifying, audited_at: nil, audit_checked_count: 0, audit_mismatch_count: 0)
    end
  end

  # Failed copies go back to pending (attempts kept) so the sweeper retries
  # them under the normal budget/backoff instead of blocking verification.
  def reset_failed_replicas!
    replicas.where(status: :failed).update_all(status: STORAGE_REPLICA_STATUS[:pending], updated_at: Time.current)
  end

  # verifying → promoting: only after a clean audit.
  def begin_promotion!
    with_lock do
      raise InvalidTransition, "campaign is #{status}, expected verifying" unless status_verifying?
      raise InvalidTransition, "audit has not run" if audited_at.blank?
      raise InvalidTransition, "audit found #{audit_mismatch_count} mismatches" if audit_mismatch_count.to_i.positive?

      counts = replica_counts
      blocking = counts[:pending].to_i + counts[:copying].to_i + counts[:failed].to_i
      if blocking.positive?
        raise InvalidTransition,
              "cannot promote yet: #{counts[:pending]} pending, #{counts[:copying]} copying, #{counts[:failed]} failed"
      end

      update!(status: :promoting)
    end
  end

  # promoting → soaking: run AFTER the deploy that switches
  # config.active_storage.service to the target and after PromotionService
  # flipped every verified replica. The config check makes flipping in the
  # wrong order fail loudly instead of stranding new uploads on the source.
  def mark_promoted!
    with_lock do
      raise InvalidTransition, "campaign is #{status}, expected promoting" unless status_promoting?
      unless self.class.configured_default_service == target_service
        raise InvalidTransition,
              "configured default is #{self.class.configured_default_service}, expected #{target_service}; deploy first"
      end
      if replicas.where(status: :verified, promoted_at: nil).exists?
        raise InvalidTransition, "unpromoted verified replicas remain; run the promotion job to completion first"
      end
      if replicas.where(status: [ :pending, :copying, :failed ]).exists?
        raise InvalidTransition, "unfinished replicas remain"
      end

      update!(status: :soaking, promoted_at: Time.current)
    end
  end

  # Back to single-provider: stop dual-write and delete target copies.
  # Only valid before promotion; after promotion use rollback (PromotionService).
  def cancel!
    with_lock do
      if %w[completed cancelled rolled_back soaking].include?(status)
        raise InvalidTransition, "cannot cancel a #{status} campaign"
      end

      update!(status: :cancelled, paused_at: nil)
    end
    enqueue_target_cleanups
  end

  # Called by the purge job when every promoted copy is cleaned.
  def complete!
    with_lock do
      return unless status_soaking?

      update!(status: :completed, completed_at: Time.current)
    end
  end

  def enqueue_target_cleanups
    replicas.where(status: [ :verified, :copying, :failed ]).find_each do |replica|
      StorageReplicas::CleanupJob.perform_later(
        campaign_id: id, replica_id: replica.id,
        provider: target_service, key: replica.blob_key
      )
    end
  end

  # Zero-filled {pending:, copying:, ...} counts for the admin page/gates.
  # group(:status) returns integer keys for the enum column; symbolize them.
  def replica_counts
    grouped = replicas.group(:status).count.transform_keys { |key| STORAGE_REPLICA_STATUS.key(key) || key.to_sym }
    STORAGE_REPLICA_STATUS.keys.index_with { 0 }.merge(grouped)
  end

  def copied_files
    counts = replica_counts
    counts[:verified].to_i + counts[:cleaned].to_i
  end

  def copied_bytes
    replicas.where(status: [ :verified, :cleaned ]).sum(:byte_size).to_i
  end

  def progress_files_percent
    return nil if snapshot_total_files.to_i.zero?

    (100.0 * copied_files / snapshot_total_files).round(1)
  end

  def progress_bytes_percent
    return nil if snapshot_total_bytes.to_i.zero?

    (100.0 * copied_bytes / snapshot_total_bytes).round(1)
  end

  private

  def source_totals
    scope = StoredFile.joins(file_attachment: :blob)
                      .where(active_storage_blobs: { service_name: source_service })
    [ scope.count, scope.sum(:file_size).to_i ]
  end

  def services_distinct
    return if source_service.blank? || target_service.blank?
    return if source_service != target_service

    errors.add(:target_service, "must differ from source_service")
  end

  def services_configured
    [ source_service, target_service ].compact_blank.each do |name|
      begin
        ActiveStorage::Blob.services.fetch(name)
      rescue KeyError
        errors.add(:base, "unknown storage service #{name.inspect} (not in config/storage.yml)")
      end
    end
  end

  def single_active_campaign
    return unless STORAGE_CAMPAIGN_ACTIVE_STATUSES.include?(status.to_sym)

    conflict = self.class.active.where.not(id: id).exists?
    errors.add(:base, "another storage campaign is already active") if conflict
  end
end
