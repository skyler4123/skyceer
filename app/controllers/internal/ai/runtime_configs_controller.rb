# frozen_string_literal: true

# Internal service-to-service endpoint for the Go chat streamer.
#
# The streamer caches this payload in memory and re-pulls it on boot, on a
# provider 401/403, every AI_CONFIG_TTL, and before an admin connection check.
# Two shared secrets are required because the response carries the provider key:
# X-Internal-Auth (AI_INTERNAL_SECRET, also used by the user-scoped authorize
# call) and X-Config-Auth (AI_STREAM_TOKEN_SECRET, the stream-signing secret).
# A holder of only one secret can neither read the key nor mint a user token.
# Never exposed to a browser; response is no-store. See docs/AI_CHAT.md.
module Internal
  module Ai
    class RuntimeConfigsController < ActionController::Base
      skip_before_action :verify_authenticity_token

      before_action :verify_service_secrets

      def show
        response.headers["Cache-Control"] = "no-store"

        unless ::Ai::Chat::Config.configured?
          return render json: { errors: [ "AI is not configured." ] }, status: :service_unavailable
        end

        render json: ::Ai::Chat::Config.runtime_payload
      end

      private

      def verify_service_secrets
        internal = secret_matches?(request.headers["X-Internal-Auth"], AI_INTERNAL_SECRET)
        config = secret_matches?(request.headers["X-Config-Auth"], AI_STREAM_TOKEN_SECRET)

        render_unauthorized unless internal && config
      end

      def secret_matches?(provided, expected)
        provided = provided.to_s
        expected = expected.to_s

        expected.present? && ActiveSupport::SecurityUtils.secure_compare(provided, expected)
      end

      def render_unauthorized
        response.headers["Cache-Control"] = "no-store"
        render json: { errors: [ "Unauthorized." ] }, status: :unauthorized
      end
    end
  end
end
