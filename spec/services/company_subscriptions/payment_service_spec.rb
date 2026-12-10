# frozen_string_literal: true

require "rails_helper"

RSpec.describe CompanySubscriptions::PaymentService do
  include ActiveSupport::Testing::TimeHelpers

  let(:company) { create(:company, :without_signup_promo, country: :us, currency: :usd) }
  let(:wallet) { company.company_wallet }
  let(:now) { Time.current.change(usec: 0) }

  def pending_plan(**attrs)
    create(:company_subscription, company: company, **attrs)
  end

  describe ".call" do
    it "activates a pending plan immediately when the queue is empty" do
      plan = pending_plan

      travel_to(now) do
        described_class.new(subscription: plan, now: now).call
      end

      plan.reload
      expect(plan.status).to eq("active")
      expect(plan.starts_at).to eq(now)
      expect(plan.expiration_date).to eq(now + 30.days)
      expect(plan.activated_at).to eq(now)
      expect(plan.renewed_from).to be_nil
      expect(wallet.reload.subscription_credit_balance).to eq(600_000)
      expect(CompanyWalletLog.last.balance_type).to eq("subscription")
      expect(CompanyWalletLog.last.change_amount).to eq(600_000)
    end

    it "schedules a pending plan after a live active plan without granting credits" do
      active = create(:company_subscription, :active, company: company)
      wallet.add_to!(balance: :subscription, amount: active.credit_amount)
      plan = pending_plan

      travel_to(now) do
        described_class.new(subscription: plan, now: now).call
      end

      plan.reload
      expect(plan.status).to eq("scheduled")
      expect(plan.starts_at).to eq(active.expiration_date)
      expect(plan.expiration_date).to eq(active.expiration_date + 30.days)
      expect(plan.renewed_from).to eq(active)
      expect(wallet.reload.subscription_credit_balance).to eq(600_000)
      expect(CompanyWalletLog.where(change_type: :credit).count).to eq(1)
    end

    it "closes an expired active plan before activating the next one" do
      expired = create(:company_subscription, :active, company: company,
        starts_at: 31.days.ago, expiration_date: 1.minute.ago)
      wallet.add_to!(balance: :subscription, amount: 300)
      plan = pending_plan

      travel_to(now) do
        described_class.new(subscription: plan, now: now).call
      end

      expect(expired.reload.status).to eq("expired")
      expect(expired.credits_expired).to eq(300)
      expect(plan.reload.status).to eq("active")
      expect(wallet.reload.subscription_credit_balance).to eq(600_000)
      expect(company.company_subscriptions.status_active.count).to eq(1)
    end

    it "is idempotent for an already active plan" do
      plan = pending_plan
      travel_to(now) { described_class.new(subscription: plan, now: now).call }

      expect {
        described_class.new(subscription: plan, now: now).call
      }.not_to change(CompanyWalletLog, :count)
    end

    it "is idempotent for an already scheduled plan" do
      active = create(:company_subscription, :active, company: company)
      plan = pending_plan
      travel_to(now) { described_class.new(subscription: plan, now: now).call }

      expect {
        described_class.new(subscription: plan, now: now).call
      }.not_to change(CompanyWalletLog, :count)
      expect(plan.reload.status).to eq("scheduled")
      expect(plan.renewed_from).to eq(active)
    end

    it "rejects a cancelled plan without changing the wallet" do
      plan = pending_plan
      plan.update_columns(status: CompanySubscription.statuses[:cancelled])
      before = wallet.subscription_credit_balance

      expect {
        described_class.new(subscription: plan, now: now).call
      }.to raise_error(described_class::Error, "Subscription is not awaiting payment")

      expect(wallet.reload.subscription_credit_balance).to eq(before)
    end

    it "rejects a company without a wallet" do
      plan = pending_plan
      wallet.destroy!

      expect {
        described_class.new(subscription: plan, now: now).call
      }.to raise_error(described_class::Error, "Company wallet is missing")
    end

    it "queues a second paid plan after the first" do
      first = pending_plan
      second = pending_plan

      travel_to(now) do
        described_class.new(subscription: first, now: now).call
        described_class.new(subscription: second, now: now).call
      end

      expect(first.reload.status).to eq("active")
      expect(second.reload.status).to eq("scheduled")
      expect(second.starts_at).to eq(first.expiration_date)
      expect(wallet.reload.subscription_credit_balance).to eq(600_000)
    end

    it "appends after the latest scheduled plan" do
      active = create(:company_subscription, :active, company: company)
      scheduled = create(:company_subscription, :scheduled, company: company,
        starts_at: active.expiration_date, expiration_date: active.expiration_date + 30.days)
      plan = pending_plan

      travel_to(now) do
        described_class.new(subscription: plan, now: now).call
      end

      expect(plan.reload.starts_at).to eq(scheduled.expiration_date)
      expect(plan.renewed_from).to eq(scheduled)
    end
  end

  describe "CompanyOrder#complete!" do
    it "activates a paid subscription order through PaymentService" do
      order = create(:company_order, :subscription, company: company)
      plan = create(:company_subscription, company: company, company_order: order)

      order.complete!

      expect(plan.reload.status).to eq("active")
      expect(wallet.reload.subscription_credit_balance).to eq(600_000)
      expect(wallet.main_credit_balance).to eq(0)
      expect(order.reload.workflow_status).to eq("completed")
    end

    it "does not add the plan grant to the main balance" do
      order = create(:company_order, :subscription, company: company)
      create(:company_subscription, company: company, company_order: order)

      order.complete!

      expect(wallet.reload.main_credit_balance).to eq(0)
      expect(wallet.promo_credit_balance).to eq(0)
    end
  end
end
