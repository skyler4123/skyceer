# frozen_string_literal: true

require "digest"

# Configuration for the in-product AI chat. The provider and model are chosen
# here, never by the browser and never by the Go streamer. The streamer pulls
# this payload (internal_ai_runtime_config_path) and caches it in memory, so the
# provider key is held only by the two services. See docs/AI_CHAT.md.
#
# Rails does not compose the documentation prompt any more: the Go streamer owns
# the corpus, the selector, and the prompt. Rails keeps the token, the quotas,
# the question log, and this configuration.
module Ai
  module Chat
    module Config
      PROVIDER = "gemini"
      # The one chat model. The Go streamer receives it in the cached runtime
      # config and uses it for both routing and answers. Change this constant to
      # move the chat model.
      MODEL = "gemini-3.5-flash-lite"
      BASE_URL = GEMINI_API_BASE_URL
      TOKEN_TTL = 300
      MAX_OUTPUT_TOKENS = 2_048
      TEMPERATURE = 0.6

      # Per-user usage protection. One token = one question, so these are
      # enforced on Companies::ChatsController#token. The Gemini key quota is
      # managed at the provider; these caps stop one employee from draining it
      # for everyone. Change these numbers, not the controller.
      REQUESTS_PER_MINUTE = 5
      QUESTIONS_PER_DAY = 50
      # Solid Queue claims executions in priority ASC order (default 0), so
      # a large positive value makes the audit-record job run last. Verified
      # against solid_queue 1.7.2 (Execution.ordered, adapter reads
      # active_job.priority) in the record-job spec.
      MESSAGE_RECORD_PRIORITY = 100

      class << self
        # The provider payload the Go streamer caches. It is the only response
        # that carries the key; see Internal::Ai::RuntimeConfigsController.
        def runtime_payload
          {
            provider: PROVIDER,
            model: MODEL,
            api_key: GEMINI_API_KEY,
            base_url: BASE_URL,
            max_output_tokens: MAX_OUTPUT_TOKENS,
            temperature: TEMPERATURE,
            config_version: api_key_fingerprint
          }
        end

        # A stable, non-reversible identifier for the key in use. Safe to show on
        # the admin page and compare with the streamer's copy.
        def api_key_fingerprint
          return if GEMINI_API_KEY.blank?

          Digest::SHA256.hexdigest(GEMINI_API_KEY)[0, 8]
        end

        def configured?
          GEMINI_API_KEY.present?
        end

        def minute_limit_message
          "You're sending questions too quickly. Wait a minute and try again."
        end

        def daily_limit_message
          "You've reached today's limit of #{QUESTIONS_PER_DAY} questions. Try again tomorrow."
        end
      end
    end
  end
end
