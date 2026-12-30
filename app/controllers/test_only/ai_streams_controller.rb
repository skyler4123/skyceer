# frozen_string_literal: true

# Test-only SSE origin for the chat feature spec. The real stream is served by
# the Go ai_stream service, which is not started by the RSpec runner; the token
# endpoint is pointed here with stub_const("AI_STREAM_URL", "/test/ai_stream").
# Never routed outside Rails.env.test?. See docs/AI_CHAT.md.
#
# Like the Go streamer, this seam reports the newest user question to
# Ai::Chat::RecordUserMessage (which enqueues the record job) before
# streaming, and a reporting failure never blocks the canned answer.
module TestOnly
  class AiStreamsController < ActionController::Base
    skip_before_action :verify_authenticity_token

    def create
      report_user_question

      stream_events([
        "data: {\"text\":\"Hello from the test stream.\"}\n\n",
        "data: {\"done\":true}\n\n"
      ])
    end

    def create_error
      stream_events([
        "data: {\"error\":\"The AI assistant is unavailable.\"}\n\n"
      ])
    end

    private

    def report_user_question
      claims = ::Ai::Chat::Token.verify(request.headers["Authorization"].to_s.delete_prefix("Bearer ").strip)
      return if claims.nil?

      question = last_user_content
      return if question.blank?

      ::Ai::Chat::RecordUserMessage.call(claims: claims, content: question)
    rescue StandardError => e
      Rails.logger.warn("[TestOnly::AiStreams] question report failed: #{e.class}")
      nil
    end

    def last_user_content
      request.body.rewind
      payload = JSON.parse(request.body.read)
      messages = payload["messages"]
      return nil unless messages.is_a?(Array)

      last_user = messages.reverse.find { |message| message.is_a?(Hash) && message["role"] == "user" }
      last_user && last_user["content"]
    rescue JSON::ParserError
      nil
    end

    def stream_events(events)
      response.headers["Content-Type"] = "text/event-stream"
      response.headers["Cache-Control"] = "no-cache"
      response.headers["X-Accel-Buffering"] = "no"

      self.response_body = Enumerator.new do |yielder|
        events.each { |event| yielder << event }
      end
    end
  end
end
