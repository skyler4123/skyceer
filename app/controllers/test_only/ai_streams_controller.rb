# frozen_string_literal: true

# Test-only SSE origin for the chat feature spec. The real stream is served by
# the Go ai_stream service, which is not started by the RSpec runner; the token
# endpoint is pointed here with stub_const("AI_STREAM_URL", "/test/ai_stream").
# Never routed outside Rails.env.test?. See docs/AI_CHAT.md.
module TestOnly
  class AiStreamsController < ActionController::Base
    skip_before_action :verify_authenticity_token

    def create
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
