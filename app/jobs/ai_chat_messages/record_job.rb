# frozen_string_literal: true

# Persists one user question reported by the Go streamer (internal ingest).
# Runs at the lowest priority on its own queue: storing the audit row must
# never compete with request-path work, and admin visibility is eventually
# consistent. Idempotent per (conversation, token jti) — a replayed report
# within the token window stores nothing extra and never overwrites.
module AiChatMessages
  class RecordJob < ApplicationJob
    queue_as :ai_chat_messages

    retry_on ActiveRecord::Deadlocked

    def perform(ai_chat_conversation_id:, company_id:, employee_id:, content:, language:, model:, token_jti:, received_at:)
      conversation = AiChatConversation.find_by(id: ai_chat_conversation_id)
      return discard("missing conversation", ai_chat_conversation_id: ai_chat_conversation_id) if conversation.nil?

      unless conversation.company_id == company_id && conversation.employee_id == employee_id
        return discard("company/employee mismatch", ai_chat_conversation_id: ai_chat_conversation_id)
      end

      record(conversation, company_id, employee_id, content, language, model, token_jti, received_at)
    rescue ActiveRecord::RecordNotUnique
      # A concurrent duplicate won the unique-index race; the row exists.
      Rails.logger.info("[AiChatMessages::RecordJob] duplicate jti ignored conversation=#{ai_chat_conversation_id}")
      nil
    end

    private

    def discard(reason, ai_chat_conversation_id:)
      Rails.logger.info("[AiChatMessages::RecordJob] discarded (#{reason}) conversation=#{ai_chat_conversation_id}")
      nil
    end

    def record(conversation, company_id, employee_id, content, language, model, token_jti, received_at)
      AiChatMessage.transaction do
        conversation.lock!
        message = AiChatMessage.find_or_initialize_by(ai_chat_conversation_id: conversation.id, source_token_jti: token_jti)
        return message unless message.new_record?

        message.company_id = company_id
        message.employee_id = employee_id
        message.content = content
        message.language = language.presence || conversation.language
        message.role = :user
        message.metadata = { "model" => model }
        message.save!

        counter_updates = { message_count: conversation.message_count + 1 }
        if conversation.last_message_at.nil? || received_at > conversation.last_message_at
          counter_updates[:last_message_at] = received_at
        end
        conversation.update_columns(counter_updates)

        message
      end
    end
  end
end
