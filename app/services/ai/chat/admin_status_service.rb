# frozen_string_literal: true

module Ai
  module Chat
    # The admin page's chatbot card. It reads local state only; no provider call.
    class AdminStatusService
      STALE_SYNC_AFTER = 15.minutes

      class << self
        def call(provider: AI_CHAT_PROVIDER)
          new(provider: provider).call
        end
      end

      def initialize(provider:)
        @provider = provider.to_s
      end

      def call
        provider_class = provider_class!
        store = AiChatStore.find_by(
          provider: @provider,
          display_name: AI_CHAT_STORE_DISPLAY_NAME
        )

        {
          provider: @provider,
          label: provider_class.label,
          configured: provider_class.configured?,
          model: AI_CHAT_MODEL.presence || provider_class.default_model,
          store: store_payload(store)
        }
      end

      private

      def provider_class!
        raise NotConfigured, "Unknown AI chat provider." unless @provider == "gemini"

        Ai::GeminiService
      end

      def store_payload(store)
        return {
          status: "pending", documents_count: 0, corpus_version: nil,
          last_synced_at: nil, stale: false, stale_sync: false, error_message: nil
        } if store.nil?

        {
          status: store.status,
          documents_count: store.documents_count,
          corpus_version: store.corpus_version,
          last_synced_at: store.last_synced_at&.utc&.iso8601,
          stale: store.stale?,
          stale_sync: store.status == "syncing" && store.updated_at < STALE_SYNC_AFTER.ago,
          error_message: store.error_message
        }
      end
    end
  end
end
