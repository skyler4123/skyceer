# frozen_string_literal: true

module StorageReplicas
  # Prunes ledger rows of campaigns completed longer than the retention
  # window; the campaign summary row stays as history (docs/STORAGE.md §10).
  class PruneJob < ApplicationJob
    queue_as :default

    def perform
      cutoff = STORAGE_CAMPAIGN_REPLICA_RETENTION_DAYS.days.ago
      StorageCampaign.where(status: :completed).where(completed_at: ...cutoff).find_each do |campaign|
        campaign.replicas.delete_all
      end
    end
  end
end
