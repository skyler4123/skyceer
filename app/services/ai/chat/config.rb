# frozen_string_literal: true

# Configuration for the in-product AI chat. The provider and model are chosen
# here, never by the browser and never by the Go streamer. The streamer asks
# Rails for this payload per stream, so the provider key is held only for the
# request lifetime. See docs/AI_CHAT.md.
#
# The system prompt is composed per message by Chatbot::Prompt: the assistant
# rules, navigation map, glossary, and answer patterns are always present, and
# a small selector adds up to five product pages/FAQ files for the question at
# hand. There is no provider-managed file store and no database state.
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

      # Identity-only fallback used when the corpus cannot be read. The normal
      # prompt comes from Chatbot::Prompt; this text never pretends the assistant
      # can see company records or product documentation.
      SYSTEM_PROMPT = Chatbot::Prompt::IDENTITY_PROMPT

      # Per-user usage protection. One token = one question, so these are
      # enforced on Companies::ChatsController#token. The Gemini key quota is
      # managed at the provider; these caps stop one employee from draining it
      # for everyone. Change these numbers, not the controller.
      REQUESTS_PER_MINUTE = 5
      QUESTIONS_PER_DAY = 50

      class << self
        def payload(user:, company:, messages: [])
          {
            provider: PROVIDER,
            model: MODEL,
            api_key: Ai::GeminiService.default_api_key,
            base_url: Ai::GeminiService.base_url,
            system_prompt: Chatbot::Prompt.build(messages: messages),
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
