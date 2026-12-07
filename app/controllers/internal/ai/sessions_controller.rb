# frozen_string_literal: true

# Setup endpoint called by the Go streamer. The response contains the Gemini
# key, so it never accepts a browser session and never logs the payload.
module Internal
  module Ai
    class SessionsController < Internal::BaseController
      def show
        render json: ::Ai::Chat::SetupService.call(session_id: params[:id])
      rescue ::Ai::Chat::NotConfigured => error
        Rails.logger.warn("[Internal::Ai::SessionsController#show] #{error.message}")
        render json: { errors: [ "The assistant is not available right now." ] },
          status: :service_unavailable
      end
    end
  end
end
