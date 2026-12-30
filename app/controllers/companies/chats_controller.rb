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
# The provider key, model, and config never appear in this response. The Go
# streamer authorizes the token against this page's employee/company and pulls
# the provider config on a separate internal call. Questions are stored for
# platform staff only (Admin::AiChatMessagesController); companies cannot read the
# log. See docs/AI_CHAT.md.
class Companies::ChatsController < Companies::ApplicationController
  # Per-employee usage protection (chat belongs to the company, and one
  # login can hold separate Employee records in several companies). One
  # token = one question, so these count questions. Declared minute-first:
  # a request stopped by the burst limit never reaches the daily filter,
  # because a rendered before_action halts the chain. The Gemini key quota
  # itself is managed at the provider; these caps stop one employee from
  # draining it for everyone. See docs/AI_CHAT.md.
  rate_limit to: ::Ai::Chat::Config::REQUESTS_PER_MINUTE,
    within: 1.minute,
    name: "questions_minute",
    by: -> { current_employee&.id || current_user.id },
    store: Rails.global_cache,
    with: -> { render_chat_limit(:minute) },
    only: :token,
    unless: -> { current_user.platform_staff? }

  # The date in the key resets the quota at the company's local midnight;
  # `within` only expires yesterday's key.
  rate_limit to: ::Ai::Chat::Config::QUESTIONS_PER_DAY,
    within: 1.day,
    name: "questions_day",
    by: -> { "employee:#{current_employee&.id || current_user.id}:#{LocalTime.today(current_company)}" },
    store: Rails.global_cache,
    with: -> { render_chat_limit(:day) },
    only: :token,
    unless: -> { current_user.platform_staff? }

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
    # Interim (pre-conversation-mint rework): materialize the browser UUID as
    # a real conversation row so the FK holds. Replaced when #token mints
    # conversations directly.
    conversation = AiChatConversation.find_or_create_by!(id: conversation_uuid(attrs[:conversation_id])) do |row|
      row.company = current_company
      row.employee = current_employee
      row.language = capture_language
      row.metadata = { "model" => ::Ai::Chat::Config::MODEL }
    end
    message = current_company.ai_chat_messages.new(
      employee: current_employee,
      content: attrs[:content],
      conversation_id: conversation.id,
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

  # Rendered by both limits instead of the token payload. The chat frontend
  # already surfaces `errors` from a failed token request.
  def render_chat_limit(kind)
    response.headers["Cache-Control"] = "no-store"
    message = kind == :minute ? ::Ai::Chat::Config.minute_limit_message : ::Ai::Chat::Config.daily_limit_message

    render json: { errors: [ message ] }, status: :too_many_requests
  end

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
