# frozen_string_literal: true

# Storage::ReplicaSyncService — copies one StoredFile original to the
# campaign target service and verifies it landed.
#
# Why it exists: the copy must stream (blob.open → tempfile → service.upload
# with the blob checksum, the same contract MirrorService uses), verify the
# source on download and the target on put, and survive races with deletion.
# The job owns retries; this service owns the copy and raises on failure.
# How it works: claim the replica (atomic, see StorageReplica#claim!) →
# bail back to pending if the campaign paused/ended meanwhile → stream-copy
# → re-check the file still exists → target.exist? probe → mark verified.
# A file deleted mid-copy becomes obsolete and its target copy is cleaned up
# by a CleanupJob carrying the captured key (the replica row may cascade away
# with the StoredFile). A missing source object raises FileNotFoundError so
# the job discards immediately instead of burning retries on lost data.
module Storage
  class ReplicaSyncService
    def self.call(replica)
      new(replica).call
    end

    def initialize(replica)
      @replica = replica
    end

    # Returns :verified, :obsolete, or :skipped (claimed by someone else,
    # campaign paused/ended, or already verified).
    def call
      return :skipped if replica.status_verified? || replica.status_obsolete? || replica.status_cleaned?
      return :skipped unless replica.claim!

      campaign = replica.campaign
      unless campaign.sync_active? && !campaign.paused? && campaign.sync_enabled_for_target?
        replica.release_claim!
        return :skipped
      end

      stored_file = StoredFile.find_by(id: replica.stored_file_id)
      blob = stored_file&.file&.blob
      return obsolete!(campaign) if blob.blank?

      target = service_for(campaign.target_service)
      source = service_for(blob.service_name)
      unless source.exist?(blob.key)
        raise ActiveStorage::FileNotFoundError, "source object missing for replica #{replica.id}"
      end

      copy_already_present = target.exist?(blob.key)
      copy_blob(blob, target) unless copy_already_present

      return obsolete!(campaign) unless StoredFile.exists?(stored_file.id)
      raise ActiveStorage::IntegrityError, "target copy missing after upload" unless target.exist?(blob.key)

      replica.mark_verified!
      :verified
    end

    private

    attr_reader :replica

    def copy_blob(blob, target)
      blob.open do |io|
        target.upload(blob.key, io, checksum: blob.checksum, **blob.service_metadata)
      end
    end

    def obsolete!(campaign)
      replica.mark_obsolete! if StorageReplica.exists?(replica.id)
      StorageReplicas::CleanupJob.perform_later(
        campaign_id: campaign.id, replica_id: replica.id,
        provider: campaign.target_service, key: replica.blob_key
      )
      :obsolete
    end

    def service_for(name)
      ActiveStorage::Blob.services.fetch(name)
    end
  end
end
