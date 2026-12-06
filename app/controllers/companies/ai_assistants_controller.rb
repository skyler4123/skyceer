# frozen_string_literal: true

# In-product AI chat (Shell-First). `show` renders only the layout shell; the
# conversation is rendered by Companies_AiAssistants_ShowController. `create`
# proxies one validated conversation to the configured provider
# (Ai::GeminiService) and returns the answer. Nothing is stored.
#
# Serves Stimulus: Companies_AiAssistants_ShowController
# Endpoints: GET  /companies/:company_id/ai_assistant -> show (HTML shell)
#            POST /companies/:company_id/ai_assistant(.json) -> create
# Docs: docs/AI_ASSISTANT.md
class Companies::AiAssistantsController < Companies::ApplicationController
  SYSTEM_PROMPT = "You are Skyceer's AI assistant. Answer clearly and concisely."
  MAX_MESSAGES = 20
  MAX_CONTENT_LENGTH = 4_000
  MAX_HISTORY_CONTENT_LENGTH = 20_000
  ALLOWED_ROLES = %w[user assistant].freeze

  class InvalidMessageError < StandardError; end

  def show
    respond_to do |format|
      format.html { render html: "", layout: true }
    end
  end

  def create
    messages = normalized_messages
    result = Ai::GeminiService.call(messages: messages, system: SYSTEM_PROMPT)

    render json: { message: { role: "assistant", content: result[:text] } }
  rescue InvalidMessageError => error
    render json: { errors: [ error.message ] }, status: :unprocessable_content
  rescue Ai::Error => error
    Rails.logger.warn("[AiAssistants] #{error.provider} #{error.code}: #{error.message}")
    render json: { errors: [ user_message_for(error) ] }, status: http_status_for(error)
  rescue StandardError => error
    Rails.logger.error("[AiAssistants] #{error.class.name}: #{error.message}")
    render json: { errors: [ "The AI assistant could not answer. Please try again." ] },
      status: :bad_gateway
  end

  private

  def normalized_messages
    raw = params[:messages]
    raise InvalidMessageError, "Send at least one message." unless raw.is_a?(Array) && raw.present?

    raw = raw.last(MAX_MESSAGES)

    messages = raw.map do |entry|
      unless entry.is_a?(ActionController::Parameters) || entry.is_a?(Hash)
        raise InvalidMessageError, "Each message needs a role and text."
      end

      role = entry[:role].to_s
      content = entry[:content]

      unless ALLOWED_ROLES.include?(role) && content.is_a?(String) && content.strip.present?
        raise InvalidMessageError, "Each message needs a role (user or assistant) and text."
      end

      # A user's input is capped tightly; a previous assistant answer is
      # replayed as history and is often longer than 4,000 characters.
      if role == "user" && content.length > MAX_CONTENT_LENGTH
        raise InvalidMessageError, "Your message must be #{MAX_CONTENT_LENGTH} characters or fewer."
      end

      if role == "assistant" && content.length > MAX_HISTORY_CONTENT_LENGTH
        raise InvalidMessageError, "The conversation history is too long."
      end

      { role: role, content: content.strip }
    end

    # After trimming, the first kept turn can be an assistant answer. Drop those
    # so the forwarded conversation always starts with the user.
    messages.shift while messages.first&.dig(:role) == "assistant"

    unless messages.last && messages.last[:role] == "user"
      raise InvalidMessageError, "The last message must be yours."
    end

    messages
  end

  def user_message_for(error)
    case error.code
    when :not_configured
      "The AI assistant is not configured. Ask an administrator to add the Gemini API key."
    when :rate_limited
      "The AI assistant is busy right now. Please try again in a moment."
    when :blocked
      "That message could not be answered. Try rephrasing it."
    when :invalid_message, :invalid_request
      "That message could not be sent. Try rephrasing it."
    else
      "The AI assistant could not answer. Please try again."
    end
  end

  def http_status_for(error)
    case error.code
    when :not_configured then :service_unavailable
    when :rate_limited then :too_many_requests
    when :blocked, :invalid_message, :invalid_request then :unprocessable_content
    else :bad_gateway
    end
  end
end
