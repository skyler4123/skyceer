# frozen_string_literal: true

require "rails_helper"

RSpec.describe CompanySubscriptions::AutoBalanceService do
  include ActiveSupport::Testing::TimeHelpers

  let(:company) { create(:company, :without_signup_promo, country: :us, currency: :usd) }
  let(:wallet) { company.company_wallet }
  let(:now) { Time.current.change(usec: 0) }

  def expired_active
    create(:company_subscription, :active, company: company,
      starts_at: 31.days.ago, expiration_date: 1.minute.ago)
  end

  def due_scheduled
    create(:company_subscription, :scheduled, company: company,
      starts_at: 1.day.ago, expiration_date: 29.days.from_now)
  end

  def future_scheduled
    create(:company_subscription, :scheduled, company: company,
      starts_at: 2.days.from_now, expiration_date: 32.days.from_now)
  end

  def run(now: self.now)
    described_class.new(company: company, now: now).call
  end

  describe ".call" do
    it "expires the active plan, forfeits its remainder, and activates the next grant" do
      active = expired_active
      next_plan = due_scheduled
      wallet.add_to!(balance: :subscription, amount: 300)

      expect { expect(run).to be(true) }
        .to change { active.reload.status }.from("active").to("expired")
        .and change { next_plan.reload.status }.from("scheduled").to("active")

      expect(active.credits_expired).to eq(300)
      expect(active.expired_at).to eq(now)
      expect(next_plan.activated_at).to eq(now)
      expect(wallet.reload.subscription_credit_balance).to eq(600_000)
      expect(wallet.total_credit_balance).to eq(600_000)
      expect(CompanyWalletLog.where(balance_type: :subscription).order(:id).last(2).pluck(:change_amount)).to eq([ -300, 600_000 ])
      expect(company.reload.workflow_status).to eq("active")
    end

    it "leaves the bucket at zero when no next plan is due" do
      active = expired_active
      wallet.add_to!(balance: :subscription, amount: 300)

      expect { expect(run).to be(true) }
        .to change { active.reload.status }.from("active").to("expired")

      expect(active.credits_expired).to eq(300)
      expect(wallet.reload.subscription_credit_balance).to eq(0)
      expect(company.reload.workflow_status).to eq("suspend")
      expect(CompanyWalletLog.where(balance_type: :subscription).order(:id).last.change_type).to eq("adjustment")
    end

    it "leaves a future scheduled plan untouched at the current boundary" do
      active = expired_active
      next_plan = future_scheduled
      wallet.add_to!(balance: :subscription, amount: 300)

      run

      expect(active.reload.status).to eq("expired")
      expect(next_plan.reload.status).to eq("scheduled")
      expect(wallet.reload.subscription_credit_balance).to eq(0)

      later = next_plan.starts_at + 1.minute
      described_class.new(company: company, now: later).call

      expect(next_plan.reload.status).to eq("active")
      expect(next_plan.activated_at).to eq(later)
      expect(wallet.reload.subscription_credit_balance).to eq(600_000)
    end

    it "activates a due scheduled plan when there is no active plan" do
      plan = due_scheduled

      expect { expect(run).to be(true) }
        .to change { plan.reload.status }.from("scheduled").to("active")

      expect(plan.activated_at).to eq(now)
      expect(wallet.reload.subscription_credit_balance).to eq(600_000)
    end

    it "ignores a due pending plan" do
      create(:company_subscription, company: company,
        starts_at: 1.day.ago, expiration_date: 29.days.from_now)

      expect(run).to be(false)
      expect(wallet.reload.subscription_credit_balance).to eq(0)
    end

    it "does nothing while an active plan is still live" do
      create(:company_subscription, :active, company: company)
      due_scheduled

      expect(run).to be(false)
      expect(wallet.reload.subscription_credit_balance).to eq(0)
    end

    it "is idempotent after the transition" do
      expired_active
      due_scheduled

      expect(run).to be(true)
      expect(run).to be(false)
      expect(wallet.reload.subscription_credit_balance).to eq(600_000)
    end

    it "activates only the earliest due plan in a backlog" do
      expired_active
      first = due_scheduled
      second = create(:company_subscription, :scheduled, company: company,
        starts_at: first.starts_at + 1.minute, expiration_date: first.expiration_date + 1.minute)
      wallet.add_to!(balance: :subscription, amount: 300)

      run

      expect(first.reload.status).to eq("active")
      expect(second.reload.status).to eq("scheduled")
      expect(wallet.reload.subscription_credit_balance).to eq(600_000)
    end

    it "keeps a system company active through the status sync" do
      active = expired_active
      wallet.add_to!(balance: :subscription, amount: 300)
      company.update_columns(workflow_status: Company.workflow_statuses[:active])
      Rails.ram_cache.delete(CacheKeyService.company_suspended(company.id))
      System.create!(code: "SYS-#{SecureRandom.hex(4)}", company: company)

      run

      expect(active.reload.status).to eq("expired")
      expect(wallet.reload.subscription_credit_balance).to eq(0)
      expect(company.reload.workflow_status).to eq("active")
    ensure
      System.where(company_id: company.id).delete_all
    end
  end
end
