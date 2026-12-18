# frozen_string_literal: true

# Storage::AuditService — verifies every verified replica's target copy:
# existence for all, full checksum download for a random sample; then stamps
# the campaign audited (begin_promotion! requires a clean audit).
#
# Why it exists: the copy job verifies at put time, but promotion is
# irreversible-ish (rollback window aside), so the gate re-probes the target
# as it is now — catching copies deleted/corrupted by anything outside the
# campaign and objects an interrupted upload left truncated (existence alone
# would pass those; the sample checksums catch the class of failure).
# How it works: batched by replica id for resumability; mismatches move back
# to failed (with an audit error) so the sweeper re-copies them, and are
# counted on the campaign. Finishing sets audited_at; any replica verified
# after that point re-blocks begin_promotion! via its normal guards.
module Storage
  class AuditService
    SAMPLE_KEY = "audit_sample_ids"

    def self.call(campaign)
      new(campaign).call
    end

    def self.process_batch(campaign, last_replica_id = nil)
      new(campaign).process_batch(last_replica_id)
    end

    def initialize(campaign)
      @campaign = campaign
    end

    # Full audit in one call (tests, small campaigns). Returns mismatch count.
    def call
      last_id = nil
      loop do
        last_id, done = process_batch(last_id)
        break if done
      end
      campaign.audit_mismatch_count
    end

    # One batch; returns [last_processed_id, done?]. A fresh run
    # (last_replica_id nil) over an already-audited campaign is a re-audit:
    # clear the previous stamp/sample so counts never double-accumulate.
    def process_batch(last_replica_id = nil)
      reset_audit_run if last_replica_id.blank? && campaign.audited_at.present?
      initialize_audit_run
      scope = campaign.replicas.where(status: :verified).order(:id)
      scope = scope.where("id > ?", last_replica_id) if last_replica_id.present?
      batch = scope.limit(STORAGE_SYNC_BATCH_COUNT).to_a
      return [ last_replica_id, true ] if batch.empty? && campaign.audit_checked_count.to_i.positive?

      mismatches = 0
      batch.each do |replica|
        next if audit_replica(replica)

        mismatches += 1
      end
      campaign.update!(audit_checked_count: campaign.audit_checked_count.to_i + batch.size,
                       audit_mismatch_count: campaign.audit_mismatch_count.to_i + mismatches)
      done = batch.size < STORAGE_SYNC_BATCH_COUNT
      finish_audit_run if done
      [ batch.last&.id, done ]
    end

    private

    attr_reader :campaign

    def reset_audit_run
      campaign.update!(audited_at: nil, audit_checked_count: 0, audit_mismatch_count: 0,
                       metadata: campaign.metadata.except(SAMPLE_KEY))
      @sample_ids = nil
    end

    def initialize_audit_run
      return if campaign.audited_at.present? && campaign.audit_checked_count.to_i.positive?
      return if campaign.metadata[SAMPLE_KEY].present?

      sample_ids = campaign.replicas.where(status: :verified).order(Arel.sql("RANDOM()"))
                           .limit(STORAGE_SYNC_AUDIT_SAMPLE_COUNT).pluck(:id)
      campaign.update!(metadata: campaign.metadata.merge(SAMPLE_KEY => sample_ids),
                       audit_checked_count: 0, audit_mismatch_count: 0)
    end

    def finish_audit_run
      campaign.update!(audited_at: Time.current,
                       metadata: campaign.metadata.except(SAMPLE_KEY))
    end

    # True when the copy checks out; false (and replica back to failed) when not.
    def audit_replica(replica)
      target = service_for(campaign.target_service)
      return fail_replica(replica, "audit: target copy missing") unless target.exist?(replica.blob_key)
      return true unless sample_ids.include?(replica.id)

      target.open(replica.blob_key, checksum: replica.checksum, verify: replica.checksum.present?) do |io|
        io.read
      end
      true
    rescue StandardError => e
      fail_replica(replica, StorageReplica.error_summary(e))
    end

    def fail_replica(replica, message)
      replica.update!(status: :failed, last_error: message.truncate(500))
      false
    end

    def sample_ids
      @sample_ids ||= Array(campaign.metadata[SAMPLE_KEY])
    end

    def service_for(name)
      ActiveStorage::Blob.services.fetch(name)
    end
  end
end
