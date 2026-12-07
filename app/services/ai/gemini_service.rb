# frozen_string_literal: true

require "json"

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

    # --- File Search control plane -------------------------------------------
    # These methods are used by Ai::Chat::SyncService. They return normalized
    # hashes and raise Ai::Error on provider failure, matching #call.

    def create_file_search_store(display_name:, embedding_model:)
      ensure_configured!

      response = with_connection_errors do
        connection.post("fileSearchStores") do |request|
          request.body = {
            displayName: display_name,
            embeddingModel: embedding_model
          }.compact
        end
      end

      raise_for(response)
      normalize_store(response.body)
    end

    def find_file_search_store(display_name:)
      ensure_configured!

      page_token = nil
      10.times do
        params = { pageSize: 1000 }
        params[:pageToken] = page_token if page_token.present?
        response = with_connection_errors { connection.get("fileSearchStores", params) }
        raise_for(response)

        body = response.body.is_a?(Hash) ? response.body : {}
        stores = Array(body["fileSearchStores"]).select { |store| store.is_a?(Hash) }
        match = stores.find { |store| store["displayName"] == display_name }
        return normalize_store(match) if match

        page_token = body["nextPageToken"]
        break if page_token.blank?
      end

      nil
    end

    def create_or_find_file_search_store(display_name:, embedding_model:)
      find_file_search_store(display_name: display_name) ||
        create_file_search_store(display_name: display_name, embedding_model: embedding_model)
    end

    # Two-step resumable Files API upload. The display name is set here because
    # importFile has no displayName field; it becomes the grounding title.
    def upload_file(io:, mime_type:, display_name:)
      ensure_configured!

      bytes = io.read
      start_response = with_connection_errors do
        upload_connection.post("/upload/v1beta/files") do |request|
          request.headers["Content-Type"] = "application/json"
          request.headers["X-Goog-Upload-Protocol"] = "resumable"
          request.headers["X-Goog-Upload-Command"] = "start"
          request.headers["X-Goog-Upload-Header-Content-Length"] = bytes.bytesize.to_s
          request.headers["X-Goog-Upload-Header-Content-Type"] = mime_type
          request.body = { file: { displayName: display_name } }.to_json
        end
      end
      raise_for(start_response)

      upload_url = start_response.headers["x-goog-upload-url"]
      if upload_url.blank?
        raise Error.new("Gemini did not return an upload URL.", provider: PROVIDER_KEY, code: :invalid_response)
      end

      finish_response = with_connection_errors do
        upload_connection.post(upload_url) do |request|
          request.headers["Content-Length"] = bytes.bytesize.to_s
          request.headers["X-Goog-Upload-Offset"] = "0"
          request.headers["X-Goog-Upload-Command"] = "upload, finalize"
          request.body = bytes
        end
      end
      raise_for(finish_response)

      file = parse_json(finish_response.body).fetch("file", {})
      name = file["name"]
      if name.blank?
        raise Error.new("Gemini did not return an uploaded file.", provider: PROVIDER_KEY, code: :invalid_response)
      end

      name
    end

    def import_file(store_name:, file_name:, custom_metadata:, chunking_config: nil)
      ensure_configured!

      response = with_connection_errors do
        connection.post("#{store_name}:importFile") do |request|
          request.body = {
            fileName: file_name,
            customMetadata: custom_metadata,
            chunkingConfig: chunking_config || {
              whiteSpaceConfig: { maxTokensPerChunk: 400, maxOverlapTokens: 40 }
            }
          }.compact
        end
      end

      raise_for(response)
      normalize_operation(response.body)
    end

    def poll_operation(operation_name:, interval: 1.0, max_attempts: 120)
      ensure_configured!

      max_attempts.times do
        response = with_connection_errors { connection.get(operation_name) }
        raise_for(response)
        operation = normalize_operation(response.body)
        return operation if operation[:done]

        sleep(interval) if interval.to_f.positive?
      end

      raise Error.new(
        "Gemini operation did not finish in time.",
        provider: PROVIDER_KEY,
        code: :request_failed
      )
    end

    def list_documents(store_name:)
      ensure_configured!

      documents = []
      page_token = nil

      10.times do
        params = { pageSize: 100 }
        params[:pageToken] = page_token if page_token.present?
        response = with_connection_errors { connection.get("#{store_name}/documents", params) }
        raise_for(response)

        body = response.body.is_a?(Hash) ? response.body : {}
        Array(body["documents"]).each do |document|
          documents << normalize_document(document) if document.is_a?(Hash)
        end
        page_token = body["nextPageToken"]
        break if page_token.blank?
      end

      documents
    end

    def delete_file(file_name:)
      ensure_configured!

      response = with_connection_errors { connection.delete(file_name) }
      return if response.status == 404

      raise_for(response)
    end

    def delete_document(document_name:)
      ensure_configured!

      response = with_connection_errors do
        connection.delete(document_name, { force: true })
      end
      return if response.status == 404

      raise_for(response)
    end

    private

    def upload_connection
      @upload_connection ||= Faraday.new(
        url: upload_origin,
        headers: { "x-goog-api-key" => api_key }
      ) do |faraday|
        faraday.options.open_timeout = OPEN_TIMEOUT_SECONDS
        faraday.options.timeout = READ_TIMEOUT_SECONDS
      end
    end

    def upload_origin
      uri = URI.parse(self.class.base_url)
      origin = "#{uri.scheme}://#{uri.host}"
      origin += ":#{uri.port}" if uri.port && uri.port != uri.default_port
      origin
    end

    def parse_json(body)
      body.is_a?(Hash) ? body : JSON.parse(body.to_s)
    rescue JSON::ParserError
      raise Error.new("Gemini returned an unreadable response.", provider: PROVIDER_KEY, code: :invalid_response)
    end

    def normalize_store(store)
      {
        name: store["name"],
        display_name: store["displayName"],
        embedding_model: store["embeddingModel"]
      }
    end

    def normalize_operation(operation)
      {
        name: operation["name"],
        done: !!operation["done"],
        response: operation["response"],
        error: operation["error"]
      }
    end

    def normalize_document(document)
      metadata = Array(document["customMetadata"]).each_with_object({}) do |entry, result|
        next unless entry.is_a?(Hash) && entry["key"].present?

        value = entry["stringValue"] || entry["numericValue"] || entry["stringListValue"]
        result[entry["key"]] = value
      end

      {
        name: document["name"],
        display_name: document["displayName"],
        custom_metadata: metadata,
        file_path: metadata["file_path"]
      }
    end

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
