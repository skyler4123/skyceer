# frozen_string_literal: true

# AI Assistant > Chat: the page shell, the short-lived stream token, and the
# internal question log capture.
#
# Serves Stimulus: Companies_Chats_ShowController
# Endpoints:
#   GET  /companies/:company_id/chat          -> HTML shell
#   POST /companies/:company_id/chat/token    -> { stream_url, token, expires_at }
#   POST /companies/:company_id/chat/messages -> { message, id } (question log)
#
# The provider key, model, and system prompt never appear in this response. The
# Go streamer trades the token for them on the internal endpoint. Questions are
# stored for Skyceer staff only (Admin::AiChatMessagesController); companies
# cannot read the log. See docs/AI_CHAT.md.
class Companies::ChatsController < Companies::ApplicationController
  def show
    respond_to do |format|
      format.html { render html: "", layout: true }
    end
  end

  def token
    now = Time.current
    response.headers["Cache-Control"] = "no-store"

    render json: {
      stream_url: AI_STREAM_URL,
      token: ::Ai::Chat::Token.issue(
        user: current_user,
        employee: current_employee,
        company: current_company,
        now: now
      ),
      expires_at: (now + ::Ai::Chat::Config::TOKEN_TTL.seconds).utc.iso8601
    }
  end

  # Best-effort capture from the chat page. A failure here is invisible to the
  # employee and must never block the answer stream.
  def record_message
    return head :no_content if current_user.platform_staff?

    attrs = capture_params
    message = current_company.ai_chat_messages.new(
      employee: current_employee,
      content: attrs[:content],
      conversation_id: conversation_uuid(attrs[:conversation_id]),
      language: capture_language,
      role: :user,
      metadata: { "model" => ::Ai::Chat::Config::MODEL }
    )

    if message.save
      render json: { message: "Question saved.", id: message.id }, status: :created
    else
      render json: { errors: message.errors.full_messages }, status: :unprocessable_content
    end
  end

  private

  # Nested params are Parameters; anything else (a string, array, absent) is a
  # malformed payload and falls through to the model's 422 instead of raising.
  def capture_params
    message = params[:message]
    return ActionController::Parameters.new unless message.respond_to?(:permit)

    message.permit(:content, :conversation_id)
  end

  def conversation_uuid(value)
    candidate = value.to_s
    return candidate if candidate.match?(/\A[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}\z/i)

    SecureRandom.uuid
  end

  def capture_language
    locale = cookies[:language_code].to_s.to_sym
    locale = DEFAULT_LOCALE unless PUBLISHED_LOCALES.include?(locale)
    locale.to_s
  end
end
