# app/controllers/legal_controller.rb
# Serves Stimulus: legal--privacy (Privacy Policy page), legal--terms (Terms of Service page)
# Endpoints: GET /privacy (privacy), GET /terms (terms) — Shell-First shells;
#            the legal copy itself lives in the JS legal content module.

class LegalController < ApplicationController
  skip_before_action :authenticate, only: %i[ privacy terms ]

  def privacy
    respond_to do |format|
      format.html { render html: "", layout: true }
      format.json { render json: { policy_key: "privacy_policy", version: PRIVACY_POLICY_VERSION } }
    end
  end

  def terms
    respond_to do |format|
      format.html { render html: "", layout: true }
      format.json { render json: { policy_key: "terms_of_service", version: TERMS_POLICY_VERSION } }
    end
  end
end
