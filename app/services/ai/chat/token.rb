# frozen_string_literal: true

require "base64"
require "openssl"

# Short-lived, stateless browser token for the Go chat streamer.
#
# Format: v2.<base64url(JSON claims)>.<HMAC-SHA256 hex>
#
# Claims identify the Employee in their Company only (emp + cid) — chat
# belongs to the company, so the login User is never in the token.
# Optional conv (AiChatConversation id) and lang claims bind the token to
# the conversation Rails minted for this page access and the capture
# language; they are omitted for platform staff (nothing is stored).
#
# The browser never sees the provider key or the model: the Go service trades
# this token for the internal config after verifying the signature. The token
# is valid for AI_CHAT token TTL (Config::TOKEN_TTL) and is requested per message.
module Ai
  module Chat
    class Token
      VERSION = "v2"
      AUDIENCE = "ai-chat"
      REQUIRED_CLAIMS = %w[emp cid jti].freeze

      class << self
        def issue(employee:, company:, now: Time.current, audience: AUDIENCE, conversation_id: nil, language: nil)
          issued_at = now.to_i
          claims = {
            "aud" => audience,
            "emp" => employee.id,
            "cid" => company.id,
            "iat" => issued_at,
            "exp" => issued_at + Config::TOKEN_TTL,
            "jti" => SecureRandom.uuid
          }
          claims["conv"] = conversation_id.to_s if conversation_id.present?
          claims["lang"] = language.to_s if language.present?

          payload = Base64.urlsafe_encode64(JSON.generate(claims), padding: false)
          "#{VERSION}.#{payload}.#{signature_for(payload)}"
        end

        # Returns the claims hash when the token is authentic, unexpired, and for
        # this audience. Returns nil for every failure — callers answer 401.
        def verify(token, now: Time.current)
          version, payload, signature = token.to_s.split(".")
          return unless version == VERSION && payload.present? && signature.present?

          return unless secure_compare(signature, signature_for(payload))

          claims = JSON.parse(Base64.urlsafe_decode64(payload))
          return unless claims.is_a?(Hash)
          return unless claims["aud"] == AUDIENCE
          return unless claims["exp"].is_a?(Integer) && claims["exp"] > now.to_i
          return unless REQUIRED_CLAIMS.all? { |key| claims[key].present? }

          claims
        rescue ArgumentError, JSON::ParserError
          nil
        end

        private

        def signature_for(payload)
          OpenSSL::HMAC.hexdigest("SHA256", AI_STREAM_TOKEN_SECRET, payload)
        end

        def secure_compare(provided, expected)
          ActiveSupport::SecurityUtils.secure_compare(provided.to_s, expected)
        end
      end
    end
  end
end
