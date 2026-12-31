# frozen_string_literal: true

# Records one user question reported by the Go streamer for storage by
# AiChatMessages::RecordJob. This is the ONLY ingest path for chat
# questions: the browser never posts question content to Rails any more.
#
# Security contract: the conversation, company, and employee are derived
# solely from the verified token claims — content is the only payload
# value consumed, so a compromised or buggy streamer cannot attribute a
# question to another conversation or tenant. Failures return the same
# generic shape the authorize endpoint uses, and nothing is enqueued.
# A token without a conversation claim is platform staff: a no-op success
# (staff questions are never stored), mirroring the old capture endpoint.
module Ai
  module Chat
    module RecordUserMessage
      class << self
        def call(claims:, content:)
          return { success: true, noop: true } if claims["conv"].blank?

          conversation = AiChatConversation.find_by(
            id: claims["conv"], company_id: claims["cid"], employee_id: claims["emp"]
          )
          return failure(:unauthorized, [ "Unauthorized." ]) if conversation.nil?

          if conversation.company.suspended?
            return failure(:forbidden, [ ::Companies::SuspendedCompanyConcern.suspended_message ])
          end

          text = content.is_a?(String) ? content.strip : ""
          return failure(:unprocessable_content, [ "Content can't be blank" ]) if text.blank?

          if text.length > AiChatMessage::MAX_CONTENT_LENGTH
            return failure(
              :unprocessable_content,
              [ "Content is too long (maximum is #{AiChatMessage::MAX_CONTENT_LENGTH} characters)" ]
            )
          end

          job = AiChatMessages::RecordJob
            .set(queue: :ai_chat_messages, priority: Config::MESSAGE_RECORD_PRIORITY)
            .perform_later(
              ai_chat_conversation_id: conversation.id,
              company_id: claims["cid"],
              employee_id: claims["emp"],
              content: text,
              language: claims["lang"].presence || conversation.language,
              model: Config::MODEL,
              token_jti: claims["jti"],
              received_at: Time.current
            )

          { success: true, job_id: job.job_id }
        end

        private

        def failure(status, errors)
          { success: false, status: status, errors: errors }
        end
      end
    end
  end
end
