# frozen_string_literal: true

require "rails_helper"

RSpec.describe "PrivacyCenter restore account", type: :request do
  around do |example|
    original = ActionController::Base.allow_forgery_protection
    ActionController::Base.allow_forgery_protection = false
    example.run
  ensure
    ActionController::Base.allow_forgery_protection = original
  end

  let!(:user) { create(:user) }
  let!(:purge) { Users::AccountErasureService.schedule(user: user) }
  let(:token) { purge.generate_token_for(:account_restore) }

  describe "GET #restore_account" do
    it "reports a valid pending purge without signing in" do
      get restore_account_privacy_center_path(token: token, format: :json)

      expect(response).to have_http_status(:ok)
      body = JSON.parse(response.body)
      expect(body["valid"]).to be(true)
      expect(body["grace_period_days"]).to eq(ACCOUNT_DELETION_GRACE_DAYS)
      expect(body["purge_at"]).to be_present
    end

    it "reports an invalid token" do
      get restore_account_privacy_center_path(token: "not-a-token", format: :json)

      body = JSON.parse(response.body)
      expect(body["valid"]).to be(false)
      expect(body["reason"]).to eq("invalid_or_expired")
    end

    it "reports an expired (past-deadline) purge as no longer restorable" do
      purge.update!(purge_at: 1.hour.ago)
      expired_token = purge.generate_token_for(:account_restore)

      get restore_account_privacy_center_path(token: expired_token, format: :json)

      body = JSON.parse(response.body)
      expect(body["valid"]).to be(false)
      expect(body["reason"]).to eq("expired")
    end

    it "reports an already-cancelled purge as no longer restorable" do
      purge.update!(status: :cancelled)

      get restore_account_privacy_center_path(token: token, format: :json)

      body = JSON.parse(response.body)
      expect(body["valid"]).to be(false)
      expect(body["reason"]).to eq("not_restorable")
    end
  end

  describe "POST #restore_account_perform" do
    it "restores the account and cancels the purge" do
      post restore_account_privacy_center_path(format: :json), params: { token: token }

      expect(response).to have_http_status(:ok)
      expect(JSON.parse(response.body)["message"]).to be_present
      expect(purge.reload.status_cancelled?).to be(true)
      expect(user.reload).to be_present
    end

    it "rejects an invalid token with the errors contract" do
      post restore_account_privacy_center_path(format: :json), params: { token: "not-a-token" }

      expect(response).to have_http_status(:unprocessable_content)
      expect(JSON.parse(response.body)["errors"]).to be_present
      expect(purge.reload.status_pending?).to be(true)
    end

    it "rejects restoring an already-cancelled purge" do
      purge.update!(status: :cancelled)

      post restore_account_privacy_center_path(format: :json), params: { token: token }

      expect(response).to have_http_status(:unprocessable_content)
      expect(JSON.parse(response.body)["errors"]).to be_present
    end

    it "rejects restoring after the account was already purged" do
      Users::AccountErasureService.purge(purge_user: purge)

      post restore_account_privacy_center_path(format: :json), params: { token: token }

      expect(response).to have_http_status(:unprocessable_content)
      expect(JSON.parse(response.body)["errors"]).to be_present
    end
  end

  describe "sign-in while scheduled" do
    it "refuses web password sign-in and creates no session" do
      post sign_in_path, params: { email: user.email, password: "Password@1234" }

      expect(response).to redirect_to(sign_in_path)
      expect(flash[:alert]).to include("scheduled for deletion")
      expect(Session.where(user_id: user.id).count).to eq(0)
    end
  end
end
