# frozen_string_literal: true

module StorageCampaigns
  # Flips blob.service_name to the campaign target in batches
  # (Storage::PromotionService); re-enqueues until no verified replica is
  # left unpromoted. Campaign stays in promoting until an operator runs
  # mark_promoted after deploying the new default service.
  class PromoteJob < ApplicationJob
    queue_as STORAGE_SYNC_QUEUE
    queue_with_priority JOB_PRIORITIES[:normal]

    retry_on StandardError, attempts: STORAGE_SYNC_MAX_ATTEMPTS, wait: :polynomially_longer

    def perform(campaign_id)
      campaign = StorageCampaign.find_by(id: campaign_id)
      return if campaign.blank? || !campaign.status_promoting?

      self.class.perform_later(campaign_id) if Storage::PromotionService.flip_batch(campaign)
    end
  end
end
