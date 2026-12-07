# frozen_string_literal: true

# AiChatStore — one provider-managed knowledge store row.
#
# Why it exists: the File Search store is external state; this row records its
# remote id, sync status, and corpus version so the admin page and setup
# endpoint can answer without a provider call.
# How it works: SyncService creates/finds the remote store and upserts this row;
# status moves pending -> syncing -> ready/failed.
# Main associations: has_many ai_knowledge_documents.
class AiChatStore < ApplicationRecord
  PROVIDERS = %w[gemini].freeze
  STATUSES = %w[pending syncing ready failed].freeze

  # --- Associations ---
  has_many :ai_knowledge_documents, dependent: :destroy

  # --- Validations ---
  validates :provider, presence: true, inclusion: { in: PROVIDERS }
  validates :remote_id, presence: true
  validates :display_name, presence: true, uniqueness: { scope: :provider }
  validates :status, presence: true, inclusion: { in: STATUSES }

  def stale?
    corpus_version != Ai::Chat::CorpusManifest.version
  end
end
