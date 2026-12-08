# frozen_string_literal: true

# AI Assistant > Chat: the page shell and the short-lived stream token.
#
# Serves Stimulus: Companies_Chats_ShowController
# Endpoints:
#   GET  /companies/:company_id/chat        -> HTML shell
#   POST /companies/:company_id/chat/token  -> { stream_url, token, expires_at }
#
# The provider key, model, and system prompt never appear in this response. The
# Go streamer trades the token for them on the internal endpoint. See
# docs/AI_CHAT.md.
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
end
