# frozen_string_literal: true

# Storage::ReplicaBackfillJob — Atomic purpose: pace a multi-provider
# backfill by enqueueing replica jobs in bounded batches, one batch per
# minute, until no incomplete records remain past the cursor.
#
# Why it exists: StoredFile.enqueue_missing_replicas (the BootTask-safe
# entry point) must return immediately — boot never copies bytes. At
# provider-switch scale (terabytes, millions of files) enqueue-all would
# flood the queue DB and saturate the source provider, so the pace is an
# explicit budget: STORAGE_REPLICATION_RECORDS_PER_MINUTE records per run.
# How it works: each run takes the next batch of incomplete records after
# the id cursor (ids are time-ordered uuidv7, so the cursor walks creation
# order exactly once per sweep), enqueues one Storage::ReplicaJob per
# record, and — when the batch was full — reschedules itself in a minute
# with the advanced cursor. A short batch ends the sweep; records whose
# replica jobs later fail permanently are picked up by the next manual
# enqueue_missing_replicas run. Pausing is simply not rescheduling: delete
# the scheduled job (or let the current run finish without its follow-up).
# Progress is observable via StoredFile.replication_status. See
# docs/STORAGE.md §10.
module Storage
  class ReplicaBackfillJob < ApplicationJob
    queue_as :storage_replication

    def perform(cursor_id = nil)
      limit = [ STORAGE_REPLICATION_RECORDS_PER_MINUTE.to_i, 1 ].max
      batch = StoredFile.missing_replicas
      batch = batch.where("stored_files.id > ?", cursor_id) if cursor_id.present?
      records = batch.order(:id).limit(limit).to_a

      records.each do |record|
        Storage::ReplicaJob.set(priority: JOB_PRIORITIES.fetch(:background)).perform_later(record.id)
      end
      return if records.size < limit

      self.class.set(wait: 1.minute, priority: JOB_PRIORITIES.fetch(:background)).perform_later(records.last.id)
    end
  end
end
