# frozen_string_literal: true

# Internal service-to-service endpoint for the Go chat streamer.
#
# There is no browser session here: the caller proves it is the streamer with
# X-Internal-Auth (AI_INTERNAL_SECRET) and proves the employee with a
# short-lived chat token. The response carries the provider key, so it is
# no-store and never reachable without both secrets. See docs/AI_CHAT.md.
#
# The streamer posts the conversation it is about to answer. Rails composes the
# documentation prompt for that question (Chatbot::Prompt); the streamer stays
# corpus-agnostic and only receives `system_prompt`.
module Internal
  module Ai
    class ChatConfigsController < ActionController::Base
      skip_before_action :verify_authenticity_token

      MAX_MESSAGES = 40
      MAX_MESSAGE_CHARS = 20_000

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

        messages = chat_messages
        return if performed?

        render json: ::Ai::Chat::Config.payload(
          user: employee.user,
          company: company,
          messages: messages
        )
      end

      private

      def chat_messages
        raw = params[:messages]
        return [] if raw.nil?

        unless raw.is_a?(Array)
          return render_invalid_messages("messages must be an array")
        end

        messages = raw.map do |message|
          hash = message.respond_to?(:to_unsafe_h) ? message.to_unsafe_h : message
          hash = {} unless hash.is_a?(Hash)

          role = hash["role"].to_s
          content = hash["content"].to_s.strip

          return render_invalid_messages("Each message needs a user or assistant role and text.") unless
            %w[user assistant].include?(role) && content.present?

          { role: role, content: content }
        end

        if messages.size > MAX_MESSAGES || messages.sum { |message| message[:content].length } > MAX_MESSAGE_CHARS
          return render_invalid_messages("The conversation is too long. Start a new chat.")
        end

        messages
      end

      def render_invalid_messages(message)
        render json: { errors: [ message ] }, status: :unprocessable_content
        []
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
