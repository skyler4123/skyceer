# app/controllers/admin/ai_providers_controller.rb
#
# Third-party AI provider status (Shell-First). Global scope — there is NO
# current_company here; Admin::ApplicationController gates on platform staff.
#
# The provider list is hardcoded on purpose: there is no registry and no
# default provider. A feature names the service it uses (Ai::GeminiService),
# and this page lists the same classes. Adding a cloud = add the service and
# add it to #provider_classes.
#
# Serves Stimulus: Admin_AiProviders_IndexController (provider list, check,
# knowledge card and sync trigger)
# Endpoints: GET /admin/ai_providers(.json),
#            POST /admin/ai_providers/:id/check(.json),
#            POST /admin/ai_providers/:id/sync_knowledge(.json),
#            GET /admin/ai_providers/:id/knowledge_status(.json)
# Docs: docs/AI_PROVIDERS.md, docs/AI_CHATBOT.md
class Admin::AiProvidersController < Admin::ApplicationController
  def index
    respond_to do |format|
      format.html { render html: "", layout: true }
      format.json do
        render json: {
          providers: provider_classes.map { |klass| provider_summary(klass) },
          chatbot: chatbot_status
        }
      end
    end
  end

  def sync_knowledge
    provider_class = find_provider
    return render json: { errors: [ "Unknown AI provider" ] }, status: :not_found unless provider_class

    unless provider_class.configured?
      return render json: { errors: [ "The AI provider is not configured." ] },
        status: :unprocessable_content
    end

    Ai::Chat::SyncCorpusJob.perform_later(provider_class.provider_key.to_s)
    render json: { message: "Knowledge sync started." }
  end

  def knowledge_status
    provider_class = find_provider
    return render json: { errors: [ "Unknown AI provider" ] }, status: :not_found unless provider_class

    render json: { chatbot: Ai::Chat::AdminStatusService.call(provider: provider_class.provider_key.to_s) }
  rescue Ai::Chat::NotConfigured => error
    Rails.logger.warn("[Admin::AiProvidersController#knowledge_status] #{error.message}")
    render json: { errors: [ "The chatbot is not configured." ] }, status: :unprocessable_content
  end

  def check
    provider_class = find_provider
    return render json: { errors: [ "Unknown AI provider" ] }, status: :not_found unless provider_class

    account = provider_class.mine
    count = account[:models].size
    account[:message] ||= "Connected. #{count} #{'model'.pluralize(count)} available."

    render json: { provider: account }
  rescue StandardError => error
    Rails.logger.error(
      "[Admin::AiProvidersController#check] #{error.class.name}: #{error.backtrace&.first(5)&.join(' | ')}"
    )
    render json: { errors: [ "Could not check the provider." ] }, status: :internal_server_error
  end

  private

  # Deliberately explicit. No registry, no default provider.
  def provider_classes
    [ Ai::GeminiService ]
  end

  def find_provider
    provider_classes.find { |klass| klass.provider_key.to_s == params[:id].to_s }
  end

  def provider_summary(klass)
    provider = klass.new
    {
      key: klass.provider_key,
      label: klass.label,
      configured: provider.configured?,
      key_fingerprint: provider.key_fingerprint,
      default_model: klass.default_model,
      base_url: klass.base_url
    }
  end

  def chatbot_status
    Ai::Chat::AdminStatusService.call
  rescue Ai::Chat::NotConfigured => error
    Rails.logger.warn("[Admin::AiProvidersController#index] #{error.message}")
    { provider: AI_CHAT_PROVIDER, label: nil, configured: false, model: nil, store: nil }
  end
end
