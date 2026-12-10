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
# Serves Stimulus: Admin_AiProviders_IndexController (provider list, check, docs context)
# Endpoints: GET /admin/ai_providers(.json),
#            POST /admin/ai_providers/:id/check(.json)
# Docs: docs/AI_PROVIDERS.md
class Admin::AiProvidersController < Admin::ApplicationController
  def index
    respond_to do |format|
      format.html { render html: "", layout: true }
      format.json do
        render json: { providers: provider_classes.map { |klass| provider_summary(klass) } }
      end
    end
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
      base_url: klass.base_url,
      knowledge: knowledge_summary(klass)
    }
  end

  # The Chat corpus is local and provider-neutral; this is a read-only view for
  # staff, not an upload. A deploy updates the docs, so there is no trigger.
  def knowledge_summary(klass)
    return unless klass == Ai::GeminiService

    Chatbot::Catalog.summary
  rescue StandardError => error
    Rails.logger.warn(
      "[Admin::AiProvidersController#knowledge_summary] #{error.class.name}: #{error.message}"
    )
    nil
  end
end
