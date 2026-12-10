# frozen_string_literal: true

# Internal service-to-service endpoint for the Go chat streamer.
#
# There is no browser session here: the caller proves it is the streamer with
# X-Internal-Auth (AI_INTERNAL_SECRET) and proves the employee with a
# short-lived chat token. This call carries no conversation and no prompt — it
# only confirms the employee still belongs to the company, the company is not
# suspended, and a provider key exists. The provider key itself travels on the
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
          user_id: @claims["sub"],
          company_id: @claims["cid"]
        )

        return render_unauthorized if company.nil? || employee.nil?

        response.headers["Cache-Control"] = "no-store"

        if company.suspended?
          return render json: { errors: [ ::Companies::SuspendedCompanyConcern.suspended_message ] },
                        status: :forbidden
        end

        unless ::Ai::Chat::Config.configured?
          return render json: { errors: [ "AI is not configured." ] }, status: :service_unavailable
        end

        render json: { user_id: employee.user_id, company_id: company.id }
      end

      private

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
