# frozen_string_literal: true

class Ai::Chat::SyncCorpusJob < ApplicationJob
  queue_as :default

  retry_on Ai::Error, wait: 1.minute, attempts: 2

  def perform(provider = AI_CHAT_PROVIDER)
    Ai::Chat::SyncService.new(provider: provider).call
  end
end
