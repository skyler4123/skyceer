# frozen_string_literal: true

# AI Assistant > Chat: the page shell and the short-lived stream token.
# Token minting also resolves the AiChatConversation for this page access:
# the browser keeps only the returned id in memory and sends it back on
# later mints in the same sitting; Rails re-validates ownership on every
# mint and creates a fresh conversation whenever the supplied id does not
# belong to the current employee in the current company. User questions
# themselves are reported by the Go streamer (internal ingest) and stored
# by a background job — never from the browser. See docs/AI_CHAT.md.
#
# Serves Stimulus: Companies_Chats_ShowController
# Endpoints:
#   GET  /companies/:company_id/chat          -> HTML shell
#   POST /companies/:company_id/chat/token    -> { stream_url, token, expires_at, conversation_id }
#
# The provider key, model, and config never appear in this response. The Go
# streamer authorizes the token against this page's employee/company and pulls
# the provider config on a separate internal call. Questions are visible to
# platform staff only (Admin::AiChatConversationsController); companies cannot
# read them.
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
    conversation = resolve_conversation

    render json: {
      stream_url: AI_STREAM_URL,
      token: ::Ai::Chat::Token.issue(
        employee: current_employee,
        company: current_company,
        now: now,
        conversation_id: conversation&.id,
        language: capture_language
      ),
      expires_at: (now + ::Ai::Chat::Config::TOKEN_TTL.seconds).utc.iso8601,
      conversation_id: conversation&.id
    }
  end

  private

  # Rendered by both limits instead of the token payload. The chat frontend
  # already surfaces `errors` from a failed token request. Because the limit
  # filters run before the action, a blocked request creates no conversation.
  def render_chat_limit(kind)
    response.headers["Cache-Control"] = "no-store"
    message = kind == :minute ? ::Ai::Chat::Config.minute_limit_message : ::Ai::Chat::Config.daily_limit_message

    render json: { errors: [ message ] }, status: :too_many_requests
  end

  # The browser-supplied id is only a pointer: it is reused solely when it
  # names a conversation owned by the current employee in this company.
  # Anything else (absent, foreign, pruned, garbage) mints a fresh row.
  # Platform staff never get a conversation (their questions are not stored).
  def resolve_conversation
    return nil if current_user.platform_staff?

    supplied = params[:conversation_id].to_s
    owned = current_company.ai_chat_conversations.find_by(id: supplied, employee_id: current_employee&.id) if supplied.present?
    return owned if owned

    current_company.ai_chat_conversations.create!(
      employee: current_employee,
      language: capture_language,
      metadata: { "model" => ::Ai::Chat::Config::MODEL }
    )
  end

  def capture_language
    locale = cookies[:language_code].to_s.to_sym
    locale = DEFAULT_LOCALE unless PUBLISHED_LOCALES.include?(locale)
    locale.to_s
  end
end
