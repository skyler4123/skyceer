# frozen_string_literal: true

# Deletes conversations that never received a message (token minted, then
# the stream never started or was rejected before reporting) once they are
# a day old. Empty rows carry no question content, and delete_all is safe:
# there are no messages or dependent rows to clean up. Idempotent — a
# second run deletes 0.
module AiChatConversations
  class PruneEmptyJob < ApplicationJob
    RETENTION = 1.day

    queue_as :default

    def perform
      pruned = 0

      loop do
        ids = AiChatConversation
          .where(created_at: ...RETENTION.ago)
          .where
          .missing(:ai_chat_messages)
          .limit(1000)
          .ids
        break if ids.empty?

        AiChatConversation.where(id: ids).delete_all
        pruned += ids.size
      end

      Rails.logger.info("[AiChatConversations::PruneEmptyJob] pruned #{pruned} empty conversations")
      pruned
    end
  end
end
