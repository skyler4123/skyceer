# frozen_string_literal: true

module StorageCampaigns
  # Rollback during the soak: flips promoted blobs back to the source in
  # batches and deletes their target copies. Ends by marking the campaign
  # rolled_back; the operator then redeploys the source as default service.
  class RollbackJob < ApplicationJob
    queue_as STORAGE_SYNC_QUEUE
    queue_with_priority JOB_PRIORITIES[:normal]

    retry_on StandardError, attempts: STORAGE_SYNC_MAX_ATTEMPTS, wait: :polynomially_longer

    def perform(campaign_id)
      campaign = StorageCampaign.find_by(id: campaign_id)
      return if campaign.blank? || !campaign.status_soaking?

      if Storage::PromotionService.flip_back_batch(campaign)
        self.class.perform_later(campaign_id)
      else
        campaign.update!(status: :rolled_back, paused_at: nil)
      end
    end
  end
end
