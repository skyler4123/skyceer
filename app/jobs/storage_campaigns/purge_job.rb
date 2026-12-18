# frozen_string_literal: true

module StorageCampaigns
  # After the soak: deletes source-provider copies of promoted replicas in
  # batches (Storage::PromotionService). When none remain the campaign
  # completes itself (StorageCampaign#complete!).
  class PurgeJob < ApplicationJob
    queue_as STORAGE_SYNC_QUEUE
    queue_with_priority JOB_PRIORITIES[:normal]

    retry_on StandardError, attempts: STORAGE_SYNC_MAX_ATTEMPTS, wait: :polynomially_longer

    def perform(campaign_id)
      campaign = StorageCampaign.find_by(id: campaign_id)
      return if campaign.blank? || !campaign.status_soaking?

      if Storage::PromotionService.purge_batch(campaign)
        self.class.perform_later(campaign_id)
      else
        campaign.complete!
      end
    end
  end
end
