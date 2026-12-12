# app/controllers/legal_controller.rb
# Serves Stimulus: legal--privacy (Privacy Policy page), legal--terms (Terms of Service page)
# Endpoints: GET /privacy (privacy), GET /terms (terms) — Shell-First shells;
#            GET /privacy.json?locale=en|vi (privacy), GET /terms.json?locale=en|vi (terms) —
#            { policy_key, version, title, effective, locale, other_title, markdown }
#            from config/legal/{locale}/*.md via Legal::ContentService.

class LegalController < ApplicationController
  skip_before_action :authenticate, only: %i[ privacy terms ]

  def privacy
    respond_with_document("privacy_policy")
  end

  def terms
    respond_with_document("terms_of_service")
  end

  private

  def respond_with_document(policy_key)
    respond_to do |format|
      format.html { render html: "", layout: true }
      format.json do
        begin
          render json: Legal::ContentService.call(locale: params[:locale], policy_key: policy_key)
        rescue Legal::ContentService::Error => e
          render json: { errors: [ e.message ] }, status: :internal_server_error
        end
      end
    end
  end
end
