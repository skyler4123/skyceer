# frozen_string_literal: true

require "rails_helper"

RSpec.describe CompanySubscriptions::CancelAutoRenewalService do
  let(:company) { create(:company, :without_signup_promo, country: :us, currency: :usd) }

  it "turns auto_renew off and leaves the active plan, expiry and credits untouched" do
    subscription = create(:company_subscription, :active, company: company, auto_renew: true)
    expiration_date = subscription.expiration_date

    result = described_class.new(company: company).call

    expect(result).to eq(subscription)
    expect(subscription.reload.auto_renew).to be(false)
    expect(subscription.reload.status_active?).to be(true)
    expect(subscription.reload.expiration_date).to eq(expiration_date)
  end

  it "is a no-op success when auto_renew is already off" do
    subscription = create(:company_subscription, :active, company: company, auto_renew: false)

    expect {
      described_class.new(company: company).call
    }.not_to raise_error

    expect(subscription.reload.auto_renew).to be(false)
    expect(subscription.reload.status_active?).to be(true)
  end

  it "fails when the company has no active plan and changes nothing (failure contract)" do
    subscription = create(:company_subscription, :expired, company: company, auto_renew: true)

    expect {
      described_class.new(company: company).call
    }.to raise_error(described_class::Error, "No active subscription plan to cancel auto-renewal for")

    expect(subscription.reload.auto_renew).to be(true)
    expect(subscription.reload.status_expired?).to be(true)
  end
end
