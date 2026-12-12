# frozen_string_literal: true

require "rails_helper"

RSpec.describe "PrivacyCenter delete account", type: :request do
  around do |example|
    original = ActionController::Base.allow_forgery_protection
    ActionController::Base.allow_forgery_protection = false
    example.run
  ensure
    ActionController::Base.allow_forgery_protection = original
  end

  let!(:company) { create(:company) }
  let!(:user) { create(:user) }
  let!(:employee) { create(:employee, company: company, user: user, name: "Normal User") }
  let!(:customer) { create(:customer, company: company, user: user) }

  def delete_params(email:, acknowledge: "1")
    { account_erasure: { email: email, acknowledge: acknowledge } }
  end

  describe "GET #delete_account" do
    it "reports eligibility and linked companies for a normal user" do
      get sign_in_for_test_path(email: user.email)

      get delete_account_privacy_center_path(format: :json)

      expect(response).to have_http_status(:ok)
      body = JSON.parse(response.body)
      expect(body["eligible"]).to be(true)
      expect(body["grace_period_days"]).to eq(ACCOUNT_DELETION_GRACE_DAYS)
      expect(body["linked_companies"]).to eq([
        { "company_id" => company.id, "name" => company.name, "kinds" => %w[customer employee] }
      ])
    end

    it "reports ineligibility for a company owner" do
      owner = company.user
      get sign_in_for_test_path(email: owner.email)

      get delete_account_privacy_center_path(format: :json)

      body = JSON.parse(response.body)
      expect(body["eligible"]).to be(false)
      expect(body["reason"]).to eq("company_owner")
    end
  end

  describe "DELETE #destroy_account" do
    it "rejects a mismatched confirmation email and deletes nothing" do
      get sign_in_for_test_path(email: user.email)

      expect {
        delete delete_account_privacy_center_path(format: :json), params: delete_params(email: "wrong@example.com")
      }.not_to change(User, :count)

      expect(response).to have_http_status(:unprocessable_content)
      expect(JSON.parse(response.body)["errors"]).to be_present
      expect(user.reload).to be_present
    end

    it "rejects an unticked acknowledgement" do
      get sign_in_for_test_path(email: user.email)

      delete delete_account_privacy_center_path(format: :json),
             params: delete_params(email: user.email, acknowledge: "0")

      expect(response).to have_http_status(:unprocessable_content)
      expect(JSON.parse(response.body)["errors"]).to be_present
      expect(user.reload).to be_present
    end

    it "schedules the deletion, destroys sessions, and keeps the account and links intact" do
      ConsentRecord.record_signup_acceptances!(user, locale: "en", source: "spec")
      get sign_in_for_test_path(email: user.email)

      expect {
        delete delete_account_privacy_center_path(format: :json), params: delete_params(email: user.email)
      }.to change(PurgeUser, :count).by(1)

      expect(response).to have_http_status(:ok)
      expect(JSON.parse(response.body)["message"]).to include("scheduled")
      expect(user.reload).to be_present
      expect(employee.reload.user).to eq(user)
      expect(customer.reload.user).to eq(user)
      expect(Session.where(user_id: user.id).count).to eq(0)

      purge = PurgeUser.sole
      expect(purge.status_pending?).to be(true)
      expect(purge.grace_period_days).to eq(ACCOUNT_DELETION_GRACE_DAYS)
      expect(purge.purge_at).to be_future
    end

    it "refuses a company owner even with correct confirmation" do
      owner = company.user
      get sign_in_for_test_path(email: owner.email)

      expect {
        delete delete_account_privacy_center_path(format: :json), params: delete_params(email: owner.email)
      }.not_to change(User, :count)

      expect(response).to have_http_status(:unprocessable_content)
      expect(JSON.parse(response.body)["errors"]).to be_present
      expect(owner.reload).to be_present
    end

    it "refuses platform staff" do
      staff = create(:user, :admin)
      get sign_in_for_test_path(email: staff.email)

      delete delete_account_privacy_center_path(format: :json), params: delete_params(email: staff.email)

      expect(response).to have_http_status(:unprocessable_content)
      expect(staff.reload).to be_present
    end
  end
end
