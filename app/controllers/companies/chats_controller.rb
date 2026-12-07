# frozen_string_literal: true

# Product chatbot page (Shell-First). The Stimulus controller owns Deep Chat
# and the short-lived session token; this controller only renders the shell and
# issues the token.
#
# Serves Stimulus: Companies_Chats_ShowController
# Endpoints: GET /companies/:company_id/chat,
#            POST /companies/:company_id/chat/session
# Docs: docs/AI_CHATBOT.md
class Companies::ChatsController < Companies::ApplicationController
  # Help content stays available while a suspended company recovers.
  skip_before_action :block_suspended_company

  def show
    respond_to do |format|
      format.html { render html: "", layout: true }
    end
  end

  def create_session
    if params[:tab_id].blank?
      return render json: { errors: [ "Missing tab identifier." ] },
        status: :unprocessable_content
    end

    unless Ai::Chat::SetupService.available?
      Rails.logger.warn("[Companies::ChatsController#session] chatbot not configured")
      return render json: { errors: [ "The assistant is not available right now." ] },
        status: :service_unavailable
    end

    session_id = SecureRandom.uuid
    result = Ai::Chat::TokenService.issue(
      user: current_user,
      company: current_company,
      employee: current_employee,
      session_id: session_id,
      tab_id: params[:tab_id].to_s
    )

    render json: {
      stream_url: AI_CHAT_STREAM_URL,
      session_id: session_id,
      token: result.token,
      expires_at: result.expires_at.utc.iso8601
    }
  end
end
