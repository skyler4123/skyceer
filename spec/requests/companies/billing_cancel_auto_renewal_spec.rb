# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Companies::Billing cancel auto-renewal", type: :request do
  let(:company) { create(:company, :without_signup_promo, country: :us, currency: :usd) }
  let(:owner) { company.user }
  let!(:subscription) { create(:company_subscription, :active, company: company, auto_renew: true) }

  around do |example|
    original = ActionController::Base.allow_forgery_protection
    ActionController::Base.allow_forgery_protection = false
    example.run
    ActionController::Base.allow_forgery_protection = original
  end

  it "owner cancels auto-renewal; the current plan stays active until its end date" do
    expiration_date = subscription.expiration_date
    get sign_in_for_test_path(email: owner.email)

    patch cancel_auto_renewal_company_billing_path(company), as: :json

    expect(response).to have_http_status(:ok)
    body = JSON.parse(response.body)
    expect(body["success"]).to be(true)
    expect(body["message"]).to include("Auto-renewal cancelled")
    expect(body["subscription_auto_renew"]).to be(false)
    expect(subscription.reload.auto_renew).to be(false)
    expect(subscription.reload.status_active?).to be(true)
    expect(subscription.reload.expiration_date).to eq(expiration_date)
  end

  it "fails without an active plan and changes nothing (failure contract)" do
    subscription.update!(status: :expired, expired_at: 1.day.ago, expiration_date: 1.day.ago)
    get sign_in_for_test_path(email: owner.email)

    expect {
      patch cancel_auto_renewal_company_billing_path(company), as: :json
    }.not_to change(subscription.reload, :auto_renew)

    expect(response).to have_http_status(:unprocessable_content)
    body = JSON.parse(response.body)
    expect(body["success"]).to be(false)
    expect(body["errors"]).to contain_exactly("No active subscription plan to cancel auto-renewal for")
  end

  it "rejects a non-owner company employee and leaves auto_renew on (failure contract)" do
    employee_user = create(:user, system_role: :company_employee)
    create(:employee, company: company, user: employee_user)
    get sign_in_for_test_path(email: employee_user.email)

    expect {
      patch cancel_auto_renewal_company_billing_path(company), as: :json
    }.not_to change(subscription.reload, :auto_renew)

    expect(response).to have_http_status(:forbidden)
    body = JSON.parse(response.body)
    expect(body["errors"]).to contain_exactly("You are not authorized to perform this action.")
  end
end
