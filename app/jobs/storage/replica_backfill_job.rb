# frozen_string_literal: true

# Storage::ReplicaBackfillJob — Atomic purpose: enqueue a ReplicaJob for
# every StoredFile missing a copy on an active provider.
#
# Why it exists: StoredFile.enqueue_missing_replicas (the BootTask-safe
# entry point) must return immediately — boot never copies bytes. This
# batch job does the enumeration off-boot and fans out per-record jobs,
# each of which re-checks the active provider list at perform time, so
# records completed manually or by the create callback simply no-op.
# How it works: StoredFile.missing_replicas.find_each enqueues
# Storage::ReplicaJob per incomplete record. See docs/STORAGE.md.
module Storage
  class ReplicaBackfillJob < ApplicationJob
    queue_as :storage_replication

    def perform
      StoredFile.missing_replicas.find_each do |record|
        Storage::ReplicaJob.perform_later(record.id)
      end
    end
  end
end
