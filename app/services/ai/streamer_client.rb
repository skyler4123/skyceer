# frozen_string_literal: true

# Rails → Go calls for the AI streamer's admin surface.
#
# Rails never calls an AI provider itself. The streamer owns the provider client,
# the cached key, and the corpus; this client only reads its key-free status and
# asks it to run a live connection check. Failures are data for the page, never
# a crash: #status returns nil, #check raises a mapped Error whose message is
# safe to toast. See docs/AI_CHAT.md.
module Ai
  class StreamerClient
    Error = Class.new(StandardError)

    OPEN_TIMEOUT_SECONDS = 2
    # A status read is local and instant; a check waits for Rails' config pull
    # (10s) plus the provider /models call, which Go bounds at 20s.
    STATUS_READ_TIMEOUT_SECONDS = 5
    CHECK_READ_TIMEOUT_SECONDS = 25

    def status
      response = connection.get("internal/ai/status") do |request|
        request.options.timeout = STATUS_READ_TIMEOUT_SECONDS
      end
      return nil unless response.success?
      return nil unless response.body.is_a?(Hash)

      response.body
    rescue Faraday::Error => error
      Rails.logger.warn("[Ai::StreamerClient] status failed: #{error.class}: #{error.message}")
      nil
    end

    def check(provider_key:)
      unless provider_key.to_s == ::Ai::Chat::Config::PROVIDER
        raise Error, "Unknown AI provider"
      end

      response = connection.post("internal/ai/check") do |request|
        request.options.timeout = CHECK_READ_TIMEOUT_SECONDS
      end
      body = response.body.is_a?(Hash) ? response.body : {}

      unless response.success?
        raise Error, Array(body["errors"]).first.presence || "The AI streamer is unreachable."
      end

      body
    rescue Faraday::Error => error
      Rails.logger.warn("[Ai::StreamerClient] check failed: #{error.class}: #{error.message}")
      raise Error, "The AI streamer is unreachable."
    end

    private

    def connection
      @connection ||= Faraday.new(
        url: AI_STREAM_INTERNAL_URL,
        headers: {
          "Accept" => "application/json",
          "X-Internal-Auth" => AI_INTERNAL_SECRET
        }
      ) do |faraday|
        faraday.request :json
        faraday.response :json
        faraday.options.open_timeout = OPEN_TIMEOUT_SECONDS
      end
    end
  end
end
