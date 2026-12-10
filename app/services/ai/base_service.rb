# frozen_string_literal: true

require "digest"

# Base class for one third-party AI provider. There is deliberately no
# registry and no default provider: the feature that needs an AI cloud names
# the concrete service (e.g. Ai::GeminiService) so a second cloud can serve a
# different purpose without changing this contract.
#
# Subclass contract:
#   .provider_key   -> Symbol (:gemini)
#   .label          -> String ("Gemini")
#   .default_model  -> String
#   .default_api_key-> String/nil (resolved from constants.rb, never ENV)
#   .base_url       -> String
#   #call(messages:, system:, model:, temperature:, max_output_tokens:)
#   #models (private) -> Array<Hash> of chat-capable models
#
# #mine is the account/key check. It never raises for provider or network
# errors; it returns the status so the admin page can render it.
module Ai
  class BaseService
    OPEN_TIMEOUT_SECONDS = 5
    READ_TIMEOUT_SECONDS = 30

    class << self
      def call(**kwargs)
        new.call(**kwargs)
      end

      def mine
        new.mine
      end

      def configured?
        new.configured?
      end

      def key_fingerprint
        new.key_fingerprint
      end

      def provider_key
        raise NotImplementedError, "#{self} must implement .provider_key"
      end

      def label
        raise NotImplementedError, "#{self} must implement .label"
      end

      def default_model
        raise NotImplementedError, "#{self} must implement .default_model"
      end

      def default_api_key
        raise NotImplementedError, "#{self} must implement .default_api_key"
      end

      def base_url
        raise NotImplementedError, "#{self} must implement .base_url"
      end
    end

    def initialize(api_key: nil, read_timeout: nil, open_timeout: nil)
      @api_key = api_key.presence || self.class.default_api_key
      @read_timeout = read_timeout || READ_TIMEOUT_SECONDS
      @open_timeout = open_timeout || OPEN_TIMEOUT_SECONDS
    end

    def call(**)
      raise NotImplementedError, "#{self.class} must implement #call"
    end

    def mine
      return mine_payload(valid: nil, message: "No API key is configured.") unless configured?

      mine_payload(valid: true, models: models)
    rescue Error => error
      mine_payload(valid: false, message: error.message)
    end

    def configured?
      api_key.present?
    end

    # A stable, non-reversible identifier for the key in use. Never return the
    # key itself to a caller or a page.
    def key_fingerprint
      return if api_key.blank?

      Digest::SHA256.hexdigest(api_key)[0, 8]
    end

    private

    attr_reader :api_key, :read_timeout, :open_timeout

    def models
      raise NotImplementedError, "#{self.class} must implement #models"
    end

    def mine_payload(valid:, models: [], message: nil)
      {
        key: self.class.provider_key,
        label: self.class.label,
        configured: configured?,
        valid: valid,
        key_fingerprint: key_fingerprint,
        default_model: self.class.default_model,
        default_model_available: valid ? models.any? { |model| model[:id] == self.class.default_model } : nil,
        base_url: self.class.base_url,
        checked_at: Time.current,
        models: models,
        message: message
      }
    end

    def connection
      @connection ||= Faraday.new(url: self.class.base_url, headers: default_headers) do |faraday|
        faraday.request :json
        faraday.response :json
        faraday.options.open_timeout = open_timeout
        faraday.options.timeout = read_timeout
      end
    end

    def default_headers
      {}
    end

    def with_connection_errors
      yield
    rescue Faraday::ParsingError
      raise Error.new(
        "#{self.class.label} returned an unreadable response.",
        provider: self.class.provider_key,
        code: :invalid_response
      )
    rescue Faraday::Error => error
      raise Error.new(
        "Could not reach #{self.class.label}: #{error.class.name.demodulize}.",
        provider: self.class.provider_key,
        code: :connection_failed
      )
    end

    def raise_for(response)
      return response if response.success?

      body = response.body.is_a?(Hash) ? response.body : {}
      provider_error = body["error"]
      message = provider_error.is_a?(Hash) ? provider_error["message"].presence : nil
      message ||= "Request failed (HTTP #{response.status})."

      raise Error.new(
        sanitize(message),
        provider: self.class.provider_key,
        code: error_code_for(response.status),
        status: response.status
      )
    end

    def sanitize(message)
      return message if api_key.blank?

      message.to_s.gsub(api_key, "[REDACTED]")
    end

    def error_code_for(status)
      case status
      when 400 then :invalid_request
      when 401, 403 then :unauthorized
      when 404 then :not_found
      when 429 then :rate_limited
      else :request_failed
      end
    end
  end
end
