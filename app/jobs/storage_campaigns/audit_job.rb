# frozen_string_literal: true

module StorageCampaigns
  # Batched verification of a campaign's target copies; re-enqueues itself
  # per batch until Storage::AuditService stamps the audit complete.
  class AuditJob < ApplicationJob
    queue_as STORAGE_SYNC_QUEUE
    queue_with_priority JOB_PRIORITIES[:normal]

    retry_on StandardError, attempts: STORAGE_SYNC_MAX_ATTEMPTS, wait: :polynomially_longer

    def perform(campaign_id, last_replica_id = nil)
      campaign = StorageCampaign.find_by(id: campaign_id)
      return if campaign.blank? || !campaign.status_verifying?

      _last_id, done = Storage::AuditService.process_batch(campaign, last_replica_id)
      self.class.perform_later(campaign_id, _last_id) unless done
    end
  end
end
