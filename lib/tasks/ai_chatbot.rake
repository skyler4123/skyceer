# frozen_string_literal: true

namespace :ai do
  namespace :chatbot do
    desc "Queue a chatbot knowledge sync for the configured provider"
    task sync: :environment do
      Ai::Chat::SyncCorpusJob.perform_later(AI_CHAT_PROVIDER)
      puts "Queued chatbot knowledge sync for #{AI_CHAT_PROVIDER}."
    end

    desc "Run a chatbot knowledge sync now"
    task sync_now: :environment do
      result = Ai::Chat::SyncService.new(provider: AI_CHAT_PROVIDER).call
      puts "Uploaded #{result.uploaded}, skipped #{result.skipped}, deleted #{result.deleted}, failed #{result.failed}."
      result.errors.each { |error| puts "  #{error}" }
    end

    desc "Show the chatbot knowledge store status"
    task status: :environment do
      store = AiChatStore.find_by(
        provider: AI_CHAT_PROVIDER,
        display_name: AI_CHAT_STORE_DISPLAY_NAME
      )
      if store.nil?
        puts "No chatbot knowledge store has been synced yet."
        next
      end

      puts "Provider: #{store.provider}"
      puts "Store: #{store.remote_id}"
      puts "Status: #{store.status}"
      puts "Documents: #{store.documents_count}"
      puts "Corpus version: #{store.corpus_version} (manifest #{Ai::Chat::CorpusManifest.version})"
      puts "Last synced: #{store.last_synced_at || 'never'}"
      puts "Error: #{store.error_message}" if store.error_message.present?
    end
  end
end
