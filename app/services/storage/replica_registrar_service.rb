# frozen_string_literal: true

# Storage::ReplicaRegistrarService — finds or creates the StorageReplica for
# one StoredFile in a campaign and enqueues its copy job (unless paused).
#
# Why it exists: two writers create replicas — the campaign sweeper
# (pre-existing files, cursor-batched) and StoredFile's after_commit hook
# (new files during dual-write). Both need the same snapshot + enqueue
# contract, and the unique [campaign_id, stored_file_id] index makes the
# race between them harmless.
# How it works: snapshot blob_key/byte_size/checksum from the attached blob
# (present before the Active Storage upload commits), find-or-create, then
# enqueue StorageReplicas::SyncJob on the storage_sync queue. A paused
# campaign still records the replica — the sweeper enqueues it on resume.
module Storage
  class ReplicaRegistrarService
    def self.call(campaign:, stored_file:)
      new(campaign: campaign, stored_file: stored_file).call
    end

    def initialize(campaign:, stored_file:)
      @campaign = campaign
      @stored_file = stored_file
    end

    def call
      return nil unless campaign.sync_enabled_for_target?

      blob = stored_file.file.blob if stored_file.file.attached?
      return nil if blob.blank?

      replica = find_or_create_replica(blob)
      return replica if replica.blank?

      StorageReplicas::SyncJob.perform_later(replica.id) unless campaign.paused?
      replica
    rescue ActiveRecord::RecordNotUnique
      campaign.replicas.find_by(stored_file_id: stored_file.id)
    end

    private

    attr_reader :campaign, :stored_file

    def find_or_create_replica(blob)
      campaign.replicas.find_or_create_by!(stored_file_id: stored_file.id) do |replica|
        replica.blob_key = blob.key
        replica.byte_size = blob.byte_size
        replica.checksum = blob.checksum
      end
    end
  end
end
