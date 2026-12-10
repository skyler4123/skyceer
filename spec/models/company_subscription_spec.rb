# frozen_string_literal: true

require "rails_helper"

RSpec.describe CompanySubscription, type: :model do
  include ActiveSupport::Testing::TimeHelpers

  let(:company) { create(:company, country: :us, currency: :usd) }

  describe "validations" do
    it "is valid with the monthly US plan snapshot" do
      subscription = build(:company_subscription, company: company)
      expect(subscription).to be_valid
    end

    it "requires the term to end after it starts" do
      time = Time.current
      subscription = build(:company_subscription, company: company,
        starts_at: time, expiration_date: time)

      expect(subscription).not_to be_valid
      expect(subscription.errors[:expiration_date]).to include("must be after the start")
    end

    it "requires the credit amount to match the bonus math" do
      subscription = build(:company_subscription, company: company, credit_amount: 500_000)

      expect(subscription).not_to be_valid
      expect(subscription.errors[:credit_amount].first).to include("600000")
    end

    it "requires the duration to match the plan" do
      subscription = build(:company_subscription, company: company, duration_days: 90)

      expect(subscription).not_to be_valid
      expect(subscription.errors[:duration_days]).to include("does not match the plan")
    end

    it "allows only one active plan per company" do
      create(:company_subscription, :active, company: company)
      second = build(:company_subscription, :active, company: company)

      expect(second).not_to be_valid
      expect(second.errors[:status]).to include("already has an active plan for this company")
    end

    it "allows multiple scheduled plans" do
      create(:company_subscription, :scheduled, company: company)
      second = build(:company_subscription, :scheduled, company: company,
        starts_at: 60.days.from_now, expiration_date: 90.days.from_now,
        company_order: create(:company_order, :subscription, company: company))

      expect(second).to be_valid
    end
  end

  describe "plan catalog" do
    it "grants 20% more credits" do
      expect(described_class.granted_credit_amount(500_000, 2_000)).to eq(600_000)
      expect(described_class.granted_credit_amount(400_000, 2_000)).to eq(480_000)
    end

    it "returns the monthly US plan and leaves longer terms disabled" do
      monthly = described_class.plan_definition(country: :us, plan_code: :monthly)
      expect(monthly).to include(duration_days: 30, enabled: true)
      expect(described_class.plan_definition(country: :us, plan_code: :quarterly)).to include(enabled: false)
      expect(described_class.plan_definition(country: :us, plan_code: :semiannual)).to include(enabled: false)
      expect(described_class.plan_definition(country: :vn, plan_code: :monthly)).to include(
        base_money_amount_cents: 10_000_000, base_credit_amount: 400_000
      )
    end
  end

  describe "#live?" do
    it "is true only for an active, unexpired plan" do
      active = create(:company_subscription, :active, company: company)
      expired = build(:company_subscription, :expired, company: company,
        company_order: create(:company_order, :subscription, company: company))

      expect(active.live?).to be true
      expect(expired.live?).to be false
      expect(build(:company_subscription, company: company).live?).to be false
    end
  end
end
