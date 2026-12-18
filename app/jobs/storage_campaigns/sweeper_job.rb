# frozen_string_literal: true

module StorageCampaigns
  # Recurring tick (config/recurring.yml, every 5 minutes): each backfilling
  # campaign registers missing replicas and enqueues due copy jobs within its
  # byte budget — see Storage::CampaignSweeperService.
  class SweeperJob < ApplicationJob
    queue_as :default

    def perform
      StorageCampaign.where(status: [ :backfilling, :verifying ]).find_each do |campaign|
        Storage::CampaignSweeperService.call(campaign)
      end
    end
  end
end
