# frozen_string_literal: true

# Storage::ReplicaJob — Atomic purpose: replicate one StoredFile to every
# active storage provider that is missing a reachable copy.
#
# Why it exists: multi-write must never couple to the upload request, so
# StoredFile enqueues this after create (and the backfill job enqueues it
# per incomplete record); a provider outage then only retries here.
# How it works: loads the record (a destroyed record is a no-op — its
# blobs are already purging via dependent: :purge_later) and delegates to
# StoredFile#replicate_missing_providers!, which re-reads the active
# provider constants at perform time (a provider removed from the list
# while jobs were queued is skipped), is idempotent, and repairs
# attachment-exists/object-missing copies under the same blob key.
# Transient storage failures retry with backoff; re-runs skip providers
# that already copied. See docs/STORAGE.md.
module Storage
  class ReplicaJob < ApplicationJob
    queue_as :storage_replication

    retry_on StandardError, wait: :exponentially_longer, attempts: 5

    def perform(stored_file_id)
      record = StoredFile.find_by(id: stored_file_id)
      return if record.nil?

      record.replicate_missing_providers!
    end
  end
end
