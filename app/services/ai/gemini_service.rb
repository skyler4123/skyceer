# frozen_string_literal: true

# Gemini adapter for the Generative Language API.
#
# Usage (callers name the cloud explicitly — there is no provider default):
#   Ai::GeminiService.call(
#     messages: [{ role: "user", content: "Hello" }],
#     system: "You are Skyceer's assistant."
#   )
#   Ai::GeminiService.mine # configured/valid/models/key fingerprint
#
# The API key comes from GEMINI_API_KEY (ENV, then the :gemini_api_key
# credential). A nil key is a valid "not configured" state. The "mine" check
# uses GET /v1beta/models: a Gemini API key cannot expose quota or billing.
module Ai
  class GeminiService < BaseService
    PROVIDER_KEY = :gemini
    LABEL = "Gemini"
    DEFAULT_MODEL = "gemini-4-hydrogen"

    class << self
      def provider_key
        PROVIDER_KEY
      end

      def label
        LABEL
      end

      def default_model
        DEFAULT_MODEL
      end

      def default_api_key
        GEMINI_API_KEY
      end

      def base_url
        GEMINI_API_BASE_URL
      end
    end

    # messages: [{ role: "user" | "assistant" | "model", content: String }]
    # system:   separate system instruction (do not put a "system" role in messages)
    def call(messages:, system: nil, model: nil, temperature: nil, max_output_tokens: nil)
      ensure_configured!
      model ||= self.class.default_model

      response = with_connection_errors do
        connection.post("models/#{model}:generateContent") do |request|
          request.body = request_body(
            messages: messages,
            system: system,
            temperature: temperature,
            max_output_tokens: max_output_tokens
          )
        end
      end

      raise_for(response)
      parse_response(response.body, model)
    end

    private

    def models
      results = []
      page_token = nil

      10.times do
        params = { pageSize: 1000 }
        params[:pageToken] = page_token if page_token.present?

        response = with_connection_errors { connection.get("models", params) }
        raise_for(response)

        body = response.body.is_a?(Hash) ? response.body : {}
        Array(body["models"]).each do |model|
          results << normalize_model(model) if model.is_a?(Hash)
        end

        page_token = body["nextPageToken"]
        break if page_token.blank?
      end

      results
        .select { |model| model[:supported_methods].include?("generateContent") }
        .sort_by { |model| model[:id] }
    end

    def default_headers
      { "x-goog-api-key" => api_key }
    end

    def ensure_configured!
      return if configured?

      raise Error.new(
        "Gemini API key is not configured.",
        provider: PROVIDER_KEY,
        code: :not_configured
      )
    end

    def request_body(messages:, system:, temperature:, max_output_tokens:)
      generation_config = {
        temperature: temperature,
        maxOutputTokens: max_output_tokens
      }.compact

      {
        contents: normalize_messages(messages),
        systemInstruction: system.present? ? { parts: [ { text: system } ] } : nil,
        generationConfig: generation_config.presence
      }.compact
    end

    def normalize_messages(messages)
      normalized = Array.wrap(messages).map do |message|
        unless message.is_a?(Hash)
          raise Error.new("Each message needs a role and content.", provider: PROVIDER_KEY, code: :invalid_message)
        end

        role = (message[:role] || message["role"]).to_s
        content = message[:content] || message["content"]

        if role.blank? || content.blank?
          raise Error.new("Each message needs a role and content.", provider: PROVIDER_KEY, code: :invalid_message)
        end

        unless %w[user assistant model].include?(role)
          raise Error.new(
            "Unsupported message role: #{role}. Use the system: keyword for system messages.",
            provider: PROVIDER_KEY,
            code: :invalid_message
          )
        end

        { role: role == "user" ? "user" : "model", parts: [ { text: content.to_s } ] }
      end

      if normalized.empty?
        raise Error.new("At least one message is required.", provider: PROVIDER_KEY, code: :invalid_message)
      end

      normalized
    end

    def parse_response(body, model)
      body = {} unless body.is_a?(Hash)
      candidate = Array(body["candidates"]).find { |entry| entry.is_a?(Hash) }
      prompt_feedback = body["promptFeedback"]
      block_reason = prompt_feedback.is_a?(Hash) ? prompt_feedback["blockReason"] : nil

      if candidate.nil? && block_reason.present?
        raise Error.new("Gemini blocked the prompt (#{block_reason}).", provider: PROVIDER_KEY, code: :blocked)
      end

      content = candidate && candidate["content"].is_a?(Hash) ? candidate["content"] : {}
      parts = Array(content["parts"]).select { |part| part.is_a?(Hash) }
      parts = parts.reject { |part| part["thought"] }
      text = parts.filter_map { |part| part["text"] }.join
      finish_reason = candidate && candidate["finishReason"]

      if text.blank?
        raise Error.new(
          "Gemini returned no text (finish reason: #{finish_reason || 'unknown'}).",
          provider: PROVIDER_KEY,
          code: :empty_response
        )
      end

      {
        provider: PROVIDER_KEY,
        model: model,
        text: text,
        finish_reason: finish_reason,
        usage: usage_from(body["usageMetadata"])
      }
    end

    def usage_from(metadata)
      return {} unless metadata.is_a?(Hash)

      {
        input_tokens: metadata["promptTokenCount"],
        output_tokens: metadata["candidatesTokenCount"],
        total_tokens: metadata["totalTokenCount"]
      }.compact
    end

    def normalize_model(model)
      {
        id: model["name"].to_s.delete_prefix("models/"),
        name: model["displayName"].presence || model["name"],
        input_token_limit: model["inputTokenLimit"],
        output_token_limit: model["outputTokenLimit"],
        supported_methods: Array(model["supportedGenerationMethods"])
      }
    end
  end
end
