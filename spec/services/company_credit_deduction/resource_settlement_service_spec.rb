# frozen_string_literal: true

require "rails_helper"

RSpec.describe CompanyCreditDeduction::ResourceSettlementService do
  let(:company) { create(:company, :without_signup_promo, country: :us, currency: :usd) }
  let(:wallet) { company.company_wallet }

  def clear_pending!
    CompanyCreditDeduction::ResourceUsageService::CHARGEABLE_TYPES.each do |type|
      wallet.claim_resource_usage!(type)
    end
    wallet.refresh_resource_pending_membership
  end

  before { clear_pending! }

  def charge!(type, count = 1)
    count.times { CompanyCreditDeduction::ResourceUsageService.charge(company: company, resource_type: type) }
  end

  it "returns false and deducts nothing when there is no pending usage" do
    expect(described_class.call(company: company)).to be false
    expect(wallet.reload.main_credit_balance).to eq(0)
  end

  it "settles the aggregated pending total from promo before main" do
    wallet.add_to!(balance: :promo, amount: 120)
    wallet.add_to!(balance: :main, amount: 500)
    charge!(:employee, 1) # 100
    charge!(:customer, 1) # 50

    expect(described_class.call(company: company)).to be true

    expect(wallet.reload.promo_credit_balance).to eq(0)
    expect(wallet.main_credit_balance).to eq(470)
    expect(wallet.pending_resource_total).to eq(0)
  end

  it "writes wallet audit rows with the per-type breakdown in metadata" do
    wallet.add_to!(balance: :main, amount: 500)
    charge!(:employee, 2)
    charge!(:customer, 1)

    described_class.call(company: company)

    log = CompanyWalletLog.where(company: company, change_type: :debit).order(:id).last
    expect(log.description).to include("Resource usage settlement")
    expect(log.metadata["breakdown"]).to eq(
      "employee" => { "credits" => 200, "count" => 2 },
      "customer" => { "credits" => 50, "count" => 1 }
    )
    expect(log.metadata["total_credits"]).to eq(250)
  end

  it "adds the settled total to daily and monthly usage without using the credit_usage counter" do
    wallet.add_to!(balance: :main, amount: 500)
    charge!(:employee, 1)

    described_class.call(company: company)

    today = Time.current.to_date
    daily = CompanyDailyUsage.find_by(company: company, usage_date: today)
    monthly = CompanyMonthlyUsage.find_by(company: company, usage_month: today.beginning_of_month)
    expect(daily.total_credits).to eq(100)
    expect(monthly.total_credits).to eq(100)
    expect(company.credit_usage_delta).to eq(0)
  end

  it "never double-charges on a second run" do
    wallet.add_to!(balance: :main, amount: 500)
    charge!(:customer, 2)

    described_class.call(company: company)
    expect { described_class.call(company: company) }
      .not_to change(wallet.reload, :main_credit_balance)
  end

  it "settles suspended companies and lets main go negative" do
    expect(company.reload.workflow_status).to eq("suspend")
    charge!(:branch, 1)

    described_class.call(company: company)

    expect(wallet.reload.main_credit_balance).to eq(-RESOURCE_USAGE_RATES[:branch])
    expect(company.reload.workflow_status).to eq("suspend")
  end

  it "releases the claimed amounts back to pending when the deduction fails" do
    wallet.add_to!(balance: :main, amount: 500)
    charge!(:employee, 1)
    allow(CompanyCreditDeduction::BaseService).to receive(:deduct_amount).and_raise(StandardError, "db down")

    expect(described_class.call(company: company)).to be false
    expect(wallet.pending_resource_credits(:employee)).to eq(RESOURCE_USAGE_RATES[:employee])
    expect(wallet.reload.main_credit_balance).to eq(500)
  end

  it "writes one always-on resource log row per settlement with breakdown metadata" do
    wallet.add_to!(balance: :main, amount: 500)
    charge!(:employee, 2)
    charge!(:customer, 1)

    expect { described_class.call(company: company) }
      .to change(CompanyUsageLog, :count).by(1)

    row = wallet.company_usage_logs.order(:id).last
    expect(row.action_type).to eq("resource_usage")
    expect(row.change_amount).to eq(-250)
    expect(row.balance_after).to eq(250)
    expect(row.description).to eq("Resource usage settlement")
    expect(row.metadata).to eq(
      "breakdown" => {
        "employee" => { "credits" => 200, "count" => 2 },
        "customer" => { "credits" => 50, "count" => 1 }
      },
      "total_credits" => 250
    )
  end

  it "removes the company from the pending set once fully settled" do
    wallet.add_to!(balance: :main, amount: 500)
    charge!(:customer, 1)
    expect(CompanyWallet.pending_resource_company_ids).to include(company.id)

    described_class.call(company: company)

    expect(CompanyWallet.pending_resource_company_ids).not_to include(company.id)
  end
end
