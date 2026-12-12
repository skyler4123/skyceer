require 'rails_helper'

RSpec.describe "Legal pages and privacy center", type: :request do
  # Request specs PATCH/POST without a browser CSRF token — disable forgery
  # for the duration, following the house pattern (see home_spec.rb).
  around do |example|
    original = ActionController::Base.allow_forgery_protection
    ActionController::Base.allow_forgery_protection = false
    example.run
    ActionController::Base.allow_forgery_protection = original
  end

  describe "GET /privacy and /terms" do
    it "serves self-hosted fonts with no Google Fonts requests" do
      get privacy_path

      expect(response.body).not_to include("fonts.googleapis.com")
      expect(response.body).not_to include("fonts.gstatic.com")
      expect(response.body).to include("Material Symbols Outlined")
      expect(response.body).to include("inter-latin")
    end

    it "renders shells for guests and reports the current versions as JSON" do
      get privacy_path
      expect(response).to have_http_status(:ok)

      get privacy_path(format: :json)
      body = JSON.parse(response.body)
      expect(body).to include(
        "policy_key" => "privacy_policy", "version" => PRIVACY_POLICY_VERSION,
        "title" => "Privacy Policy", "locale" => "en", "other_title" => "Terms of Service"
      )
      expect(body["markdown"]).to include("## Who we are")

      get terms_path(format: :json)
      terms_body = JSON.parse(response.body)
      expect(terms_body).to include("policy_key" => "terms_of_service", "version" => TERMS_POLICY_VERSION)
      expect(terms_body["markdown"]).to include("## Annex A")
      expect(terms_body["markdown"]).to include("turn off auto-renewal at any time in the app")
    end

    it "serves the Vietnamese document for locale=vi" do
      get privacy_path(format: :json), params: { locale: "vi" }

      body = JSON.parse(response.body)
      expect(response).to have_http_status(:ok)
      expect(body).to include("locale" => "vi", "title" => "Chính sách quyền riêng tư", "other_title" => "Điều khoản dịch vụ")
      expect(body["markdown"]).to include("## Chúng tôi là ai")

      get terms_path(format: :json), params: { locale: "vi" }
      terms_body = JSON.parse(response.body)
      expect(terms_body).to include("locale" => "vi", "version" => TERMS_POLICY_VERSION)
      expect(terms_body["markdown"]).to include("## Phụ lục A")
    end

    it "falls back to the English document for an unsupported locale" do
      get privacy_path(format: :json), params: { locale: "fr" }

      body = JSON.parse(response.body)
      expect(response).to have_http_status(:ok)
      expect(body).to include("locale" => "en", "title" => "Privacy Policy")
    end
  end

  describe "Privacy center" do
    it "requires sign-in" do
      get privacy_center_path(format: :json)

      expect(response).not_to have_http_status(:ok)
    end

    it "records marketing withdrawal for the signed-in user" do
      user = create(:user)
      ConsentRecord.record_signup_acceptances!(user, locale: "en", source: "spec", marketing: true)
      get sign_in_for_test_path(email: user.email)

      patch privacy_center_path(format: :json), params: { marketing_consent: "0" }

      body = JSON.parse(response.body)
      expect(body["success"]).to be(true)
      expect(user.consent_records.order(:created_at).where(policy_key: "marketing").last.action_withdrawn?).to be(true)
      expect(body.dig("consents", "marketing", "granted")).to be(false)
    end

    it "rejects account recreation without policy acceptance (failure contract)" do
      expect {
        post sign_up_path, params: { email: "no-consent@example.com", password: "Password@1234", password_confirmation: "Password@1234" }
      }.not_to change(User, :count)
      expect(response).to redirect_to(sign_up_path)
    end
  end
end
