# frozen_string_literal: true

require "openssl"
require "digest"

module Ai
  module Chat
    # HMAC contract between the Go streamer and the Rails internal endpoint.
    # The signature covers timestamp, method, path, and the SHA-256 of the body.
    class InternalSignature
      WINDOW_SECONDS = 30

      def self.signature_for(secret:, timestamp:, method:, path:, body:)
        OpenSSL::HMAC.hexdigest(
          "SHA256",
          secret.to_s,
          "#{timestamp}\n#{method}\n#{path}\n#{Digest::SHA256.hexdigest(body.to_s)}"
        )
      end

      def self.valid?(secret:, timestamp:, signature:, method:, path:, body:)
        return false if timestamp.blank? || signature.blank?
        return false if (Time.current.to_i - timestamp.to_i).abs > WINDOW_SECONDS

        ActiveSupport::SecurityUtils.secure_compare(
          signature_for(secret: secret, timestamp: timestamp, method: method, path: path, body: body),
          signature
        )
      end
    end
  end
end
