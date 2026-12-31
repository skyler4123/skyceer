# frozen_string_literal: true

# Internal service-to-service endpoint: the Go streamer reports each new
# user question here (last user message of the validated stream array) so
# Rails can store it via AiChatMessages::RecordJob. Auth mirrors
# ChatAuthorizationsController: X-Internal-Auth plus the same short-lived
# chat token, re-verified here; tenant/conversation come from the signed
# claims only — the body may carry nothing but `content`. Staff tokens
# (no conversation claim) are a no-op 204. See docs/AI_CHAT.md.
#
# Endpoints: POST /internal/ai/chat_messages(.json) -> 202 { message, id }
module Internal
  module Ai
    class ChatMessagesController < ActionController::Base
      skip_before_action :verify_authenticity_token

      before_action :no_store
      before_action :verify_internal_secret
      before_action :verify_chat_token

      def create
        result = ::Ai::Chat::RecordUserMessage.call(claims: @claims, content: params[:content])

        return head :no_content if result[:noop]
        unless result[:success]
          return render json: { errors: result[:errors] }, status: result[:status] || :unprocessable_content
        end

        render json: { message: "Question queued.", id: result[:job_id] }, status: :accepted
      end

      private

      def no_store
        response.headers["Cache-Control"] = "no-store"
      end

      def verify_internal_secret
        provided = request.headers["X-Internal-Auth"].to_s
        expected = AI_INTERNAL_SECRET.to_s

        return if provided.present? && ActiveSupport::SecurityUtils.secure_compare(provided, expected)

        render_unauthorized
      end

      def verify_chat_token
        raw = request.headers["Authorization"].to_s.delete_prefix("Bearer ").strip
        @claims = ::Ai::Chat::Token.verify(raw)
        render_unauthorized if @claims.nil?
      end

      def render_unauthorized
        render json: { errors: [ "Unauthorized." ] }, status: :unauthorized
      end
    end
  end
end
