# frozen_string_literal: true

# Configuration for the in-product AI chat. The provider and model are chosen
# here, never by the browser and never by the Go streamer. The streamer asks
# Rails for this payload per stream, so the provider key is held only for the
# request lifetime. See docs/AI_CHAT.md.
#
# The prompt is identity-only on purpose: there is no RAG/corpus in phase 1 and
# the assistant must never pretend to see company records. Phase 2 replaces the
# prompt source, not this contract.
module Ai
  module Chat
    module Config
      PROVIDER = "gemini"
      # Chat-specific model, deliberately separate from
      # Ai::GeminiService::DEFAULT_MODEL. The free tier for gemini-4-hydrogen is
      # 3 RPM / 20 RPD and it frequently returns 503 high-demand; 3.5 Flash Lite
      # has 15 RPM / 500 RPD headroom. The Go streamer still retries transient
      # 5xx. Change this one constant to move the chat model.
      MODEL = "gemini-3.5-flash-lite"
      TOKEN_TTL = 90
      MAX_OUTPUT_TOKENS = 2_048
      TEMPERATURE = 0.6

      # Per-user usage protection. One token = one question, so these are
      # enforced on Companies::ChatsController#token. The Gemini key quota is
      # managed at the provider; these caps stop one employee from draining it
      # for everyone. Change these numbers, not the controller.
      REQUESTS_PER_MINUTE = 5
      QUESTIONS_PER_DAY = 50

      SYSTEM_PROMPT = <<~PROMPT.strip
        You are Skyceer's in-product AI assistant. You help people use the Skyceer business platform.
        You cannot see the user's company records, files, account data, or permissions. Never claim to.
        You have no product documentation in this conversation. If you are asked about a specific Skyceer screen,
        label, permission, or behavior and you are not certain, say you are not sure and point the user to
        System > FAQ or System > Help Center instead of guessing. Never invent features, prices, or timelines.
        If asked whether messages are recorded, say that questions are recorded and may be reviewed by Skyceer
        staff to improve the product, and that answers are not stored.
        Do not give web addresses. Answer in the same language as the user. Be concise.
      PROMPT

      class << self
        def payload(user:, company:)
          {
            provider: PROVIDER,
            model: MODEL,
            api_key: Ai::GeminiService.default_api_key,
            base_url: Ai::GeminiService.base_url,
            system_prompt: SYSTEM_PROMPT,
            max_output_tokens: MAX_OUTPUT_TOKENS,
            temperature: TEMPERATURE,
            user_id: user.id,
            company_id: company.id
          }
        end

        def configured?
          Ai::GeminiService.default_api_key.present?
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
