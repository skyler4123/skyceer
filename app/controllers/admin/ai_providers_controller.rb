# app/controllers/admin/ai_providers_controller.rb
#
# Third-party AI provider status (Shell-First). Global scope — there is NO
# current_company here; Admin::ApplicationController gates on platform staff.
#
# Rails does not call the provider. The Go ai_stream service owns the provider
# client, the cached key, and the documentation corpus; this page merges Rails'
# key fingerprint and limits with the streamer's key-free status, and proxies a
# live connection check. The key stays in GEMINI_API_KEY (ENV/credentials); a new
# key is a deploy, and the streamer refreshes it on boot, on a TTL, on a
# provider 401/403, and before a check. See docs/AI_PROVIDERS.md.
#
# Serves Stimulus: Admin_AiProviders_IndexController (provider card, streamer status, check)
# Endpoints: GET /admin/ai_providers(.json),
#            POST /admin/ai_providers/:id/check(.json)
# Docs: docs/AI_PROVIDERS.md
class Admin::AiProvidersController < Admin::ApplicationController
  PROVIDER_LABEL = "Gemini"

  def index
    respond_to do |format|
      format.html { render html: "", layout: true }
      format.json { render json: { providers: [ provider_summary ] } }
    end
  end

  def check
    unless params[:id].to_s == ::Ai::Chat::Config::PROVIDER
      return render json: { errors: [ "Unknown AI provider" ] }, status: :not_found
    end

    result = ::Ai::StreamerClient.new.check(provider_key: ::Ai::Chat::Config::PROVIDER)

    render json: {
      provider: result.merge(
        "label" => PROVIDER_LABEL,
        "configured" => ::Ai::Chat::Config.configured?
      )
    }
  rescue ::Ai::StreamerClient::Error => error
    render json: { errors: [ error.message ] }, status: :service_unavailable
  rescue StandardError => error
    Rails.logger.error(
      "[Admin::AiProvidersController#check] #{error.class.name}: #{error.backtrace&.first(5)&.join(' | ')}"
    )
    render json: { errors: [ "Could not check the provider." ] }, status: :internal_server_error
  end

  private

  def provider_summary
    fingerprint = ::Ai::Chat::Config.api_key_fingerprint
    status = ::Ai::StreamerClient.new.status

    {
      key: ::Ai::Chat::Config::PROVIDER,
      label: PROVIDER_LABEL,
      configured: ::Ai::Chat::Config.configured?,
      key_fingerprint: fingerprint,
      model: ::Ai::Chat::Config::MODEL,
      base_url: ::Ai::Chat::Config::BASE_URL,
      streamer: streamer_summary(status, fingerprint),
      usage: usage_summary
    }
  end

  # The streamer reports the key fingerprint it holds, never the key. Comparing
  # it with Rails' fingerprint is the sync signal after a rotation.
  def streamer_summary(status, fingerprint)
    return { reachable: false } if status.blank?

    streamer_fingerprint = status["key_fingerprint"]

    {
      reachable: true,
      key_fingerprint: streamer_fingerprint,
      in_sync: streamer_fingerprint.present? && streamer_fingerprint == fingerprint,
      model: status["model"],
      config_refreshed_at: status["config_refreshed_at"],
      last_error: status["last_error"],
      corpus: status["corpus"] || {},
      corpus_loaded_at: status["corpus_loaded_at"],
      last_usage: status["last_usage"]
    }
  end

  # Local usage we own. Provider quota is not exposed by the Gemini API.
  # Question counts come from stored user messages (reported by the Go
  # streamer, persisted by the record job), so they lag by one job run.
  def usage_summary
    now = Time.current

    {
      questions_today: AiChatMessage.where(created_at: now.beginning_of_day..).count,
      questions_week: AiChatMessage.where(created_at: 7.days.ago..).count,
      limits: {
        per_minute: ::Ai::Chat::Config::REQUESTS_PER_MINUTE,
        per_employee_day: ::Ai::Chat::Config::QUESTIONS_PER_DAY
      }
    }
  end
end
