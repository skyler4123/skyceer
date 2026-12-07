# frozen_string_literal: true

# AiKnowledgeDocument — sync state for one ingested corpus file.
#
# Why it exists: the sync reconciler needs the checksum and remote document id
# for every file so a second run uploads only changes and never duplicates.
# How it works: SyncService upserts one row per manifest entry; status moves
# pending -> synced/failed.
# Main associations: belongs_to ai_chat_store.
class AiKnowledgeDocument < ApplicationRecord
  STATUSES = %w[pending synced failed].freeze

  # --- Associations ---
  belongs_to :ai_chat_store

  # --- Validations ---
  validates :file_path, presence: true, uniqueness: { scope: :ai_chat_store_id }
  validates :sha256, presence: true
  validates :status, presence: true, inclusion: { in: STATUSES }
end
