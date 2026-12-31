# frozen_string_literal: true

# Internal service-to-service endpoint for the Go chat streamer.
#
# There is no browser session here: the caller proves it is the streamer with
# X-Internal-Auth (AI_INTERNAL_SECRET) and proves the employee with a
# short-lived chat token. This call carries no prompt and no message text —
# it only confirms the employee still belongs to the company, the company is
# not suspended, a provider key exists, and (when the token carries a conv
# claim) that the conversation belongs to this employee/company. The provider
# key itself travels on the
# separate runtime-config call. See docs/AI_CHAT.md.
module Internal
  module Ai
    class ChatAuthorizationsController < ActionController::Base
      skip_before_action :verify_authenticity_token

      before_action :verify_internal_secret
      before_action :verify_chat_token

      def show
        company = Company.find_by(id: @claims["cid"])
        employee = Employee.find_by(
          id: @claims["emp"],
          company_id: @claims["cid"]
        )

        return render_unauthorized if company.nil? || employee.nil?

        conversation = authorized_conversation(company, employee)
        return render_unauthorized if conversation == :mismatch

        response.headers["Cache-Control"] = "no-store"

        if company.suspended?
          return render json: { errors: [ ::Companies::SuspendedCompanyConcern.suspended_message ] },
                        status: :forbidden
        end

        unless ::Ai::Chat::Config.configured?
          return render json: { errors: [ "AI is not configured." ] }, status: :service_unavailable
        end

        render json: {
          employee_id: employee.id,
          company_id: company.id,
          conversation_id: conversation&.id
        }
      end

      private

      # Tokens without a conv claim (platform staff, pre-conversation
      # rollout) authorize with conversation = nil. A present conv claim
      # must name a conversation this employee owns in this company.
      def authorized_conversation(company, employee)
        conv_id = @claims["conv"]
        return nil if conv_id.blank?

        conversation = AiChatConversation.find_by(
          id: conv_id, company_id: company.id, employee_id: employee.id
        )
        conversation || :mismatch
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
        response.headers["Cache-Control"] = "no-store"
        render json: { errors: [ "Unauthorized." ] }, status: :unauthorized
      end
    end
  end
end
