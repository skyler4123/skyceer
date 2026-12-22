# frozen_string_literal: true

require "rails_helper"

RSpec.describe SystemReferralsController, type: :request do
  around do |example|
    original = ActionController::Base.allow_forgery_protection
    ActionController::Base.allow_forgery_protection = false
    example.run
  ensure
    ActionController::Base.allow_forgery_protection = original
  end

  let(:company) { create(:company) }
  let(:owner) { company.user }

  describe "GET /system_referral.json" do
    it "returns the owner's code and pool state" do
      get sign_in_for_test_path(email: owner.email)
      get system_referral_path(format: :json)

      expect(response).to have_http_status(:ok)
      body = JSON.parse(response.body)
      expect(body["code"]).to match(/\AREF-/)
      expect(body["available_credits"]).to eq(0)
      expect(body["stats"]["invited_count"]).to eq(0)
    end

    it "forbids non-owner users" do
      employee_user = create(:user)
      get sign_in_for_test_path(email: employee_user.email)
      get system_referral_path(format: :json)

      expect(response).to have_http_status(:forbidden)
      expect(JSON.parse(response.body)["errors"]).to be_present
    end
  end

  describe "POST /system_referral/redeem" do
    before { get sign_in_for_test_path(email: owner.email) }

    it "rejects an unknown code with a 422 errors payload" do
      post redeem_system_referral_path, params: { code: "REF-BOGUS123" }, as: :json

      expect(response).to have_http_status(:unprocessable_content)
      expect(JSON.parse(response.body)["errors"]).to be_present
      expect(SystemReferralAppointment.where(referred_user: owner)).not_to exist
    end

    it "creates a pending appointment for a valid code" do
      other = create(:system_referral)
      post redeem_system_referral_path, params: { code: other.code }, as: :json

      expect(response).to have_http_status(:ok)
      body = JSON.parse(response.body)
      expect(body["success"]).to eq(true)
      expect(body["state"]["my_redemption"]["status"]).to eq("pending")
    end
  end

  describe "POST /system_referral/allocate" do
    before { get sign_in_for_test_path(email: owner.email) }

    it "rejects allocation into another user's company" do
      create(:system_referral, :with_pool, user: owner)
      other_company = create(:company)

      post allocate_system_referral_path,
           params: { company_id: other_company.id, amount: 10 }, as: :json

      expect(response).to have_http_status(:unprocessable_content)
      expect(JSON.parse(response.body)["errors"]).to be_present
    end

    it "allocates pool credits into the owner's company" do
      referral = create(:system_referral, :with_pool, user: owner)
      before = company.company_wallet.reload.promo_credit_balance

      post allocate_system_referral_path,
           params: { company_id: company.id, amount: 100 }, as: :json

      expect(response).to have_http_status(:ok)
      expect(referral.reload.available_credits).to eq(900)
      expect(company.company_wallet.reload.promo_credit_balance).to eq(before + 100)
    end
  end
end
