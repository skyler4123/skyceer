# frozen_string_literal: true

require "rails_helper"

RSpec.describe CompanySubscriptions::AutoBalanceJob do
  include ActiveSupport::Testing::TimeHelpers

  let(:now) { Time.current.change(usec: 0) }

  def expired_plan(company)
    create(:company_subscription, :active, company: company,
      starts_at: 31.days.ago, expiration_date: 1.minute.ago)
  end

  def due_plan(company)
    create(:company_subscription, :scheduled, company: company,
      starts_at: 1.day.ago, expiration_date: 29.days.from_now)
  end

  it "transitions due companies and leaves unrelated ones alone" do
    due_company = create(:company, :without_signup_promo, country: :us, currency: :usd)
    live_company = create(:company, :without_signup_promo, country: :us, currency: :usd)
    due = expired_plan(due_company)
    live = create(:company_subscription, :active, company: live_company)

    described_class.perform_now(now)

    expect(due.reload.status).to eq("expired")
    expect(live.reload.status).to eq("active")
  end

  it "activates a due scheduled plan with no active plan" do
    company = create(:company, :without_signup_promo, country: :us, currency: :usd)
    plan = due_plan(company)

    described_class.perform_now(now)

    expect(plan.reload.status).to eq("active")
    expect(company.company_wallet.reload.subscription_credit_balance).to eq(600_000)
  end

  it "does nothing when no plan is due" do
    company = create(:company, :without_signup_promo, country: :us, currency: :usd)
    active = create(:company_subscription, :active, company: company)

    expect {
      described_class.perform_now(now)
    }.not_to change(CompanyWalletLog, :count)

    expect(active.reload.status).to eq("active")
  end

  it "continues after one company raises" do
    bad_company = create(:company, :without_signup_promo, country: :us, currency: :usd)
    good_company = create(:company, :without_signup_promo, country: :us, currency: :usd)
    bad = expired_plan(bad_company)
    good = expired_plan(good_company)
    bad_company.company_wallet.update_columns(subscription_credit_balance: -1)

    expect {
      described_class.perform_now(now)
    }.not_to raise_error

    expect(bad.reload.status).to eq("active")
    expect(good.reload.status).to eq("expired")
  end

  it "does not create orders for the inert auto_renew flag" do
    company = create(:company, :without_signup_promo, country: :us, currency: :usd)
    plan = expired_plan(company)
    plan.update_columns(auto_renew: true)

    expect {
      described_class.perform_now(now)
    }.not_to change(CompanyOrder, :count)

    expect(plan.reload.status).to eq("expired")
  end
end
