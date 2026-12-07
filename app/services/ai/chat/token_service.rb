# frozen_string_literal: true

require "jwt"

module Ai
  module Chat
    # Issues the short-lived JWT the browser presents to the Go streamer.
    # The Go service verifies it before touching Rails or Gemini.
    class TokenService
      Result = Struct.new(:token, :expires_at, keyword_init: true)

      def self.issue(user:, company:, employee:, session_id:, tab_id:)
        now = Time.current
        expires_at = now + AI_CHAT_TOKEN_TTL.seconds
        claims = {
          sub: user.id,
          company_id: company.id,
          employee_id: employee&.id,
          session_id: session_id,
          tab_id: tab_id,
          aud: "ai-stream",
          iat: now.to_i,
          exp: expires_at.to_i,
          jti: SecureRandom.uuid
        }.compact

        Result.new(
          token: JWT.encode(claims, AI_STREAM_JWT_SECRET, "HS256"),
          expires_at: expires_at
        )
      end
    end
  end
end
