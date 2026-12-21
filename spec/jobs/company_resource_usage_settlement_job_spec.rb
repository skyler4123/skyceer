# frozen_string_literal: true

require "rails_helper"

RSpec.describe CompanyResourceUsageSettlementJob do
  let(:company) { create(:company, :without_signup_promo, country: :us, currency: :usd) }
  let(:wallet) { company.company_wallet }

  before do
    CompanyCreditDeduction::ResourceUsageService::CHARGEABLE_TYPES.each { |t| wallet.claim_resource_usage!(t) }
    wallet.refresh_resource_pending_membership
  end

  it "settles every company in the pending set" do
    other = create(:company, :without_signup_promo, country: :us, currency: :usd)
    # Company creation charges its owner employee; clear it for a known baseline.
    CompanyCreditDeduction::ResourceUsageService::CHARGEABLE_TYPES.each { |t| other.company_wallet.claim_resource_usage!(t) }
    other.company_wallet.refresh_resource_pending_membership
    other.company_wallet.add_to!(balance: :main, amount: 500)
    wallet.add_to!(balance: :main, amount: 500)
    CompanyCreditDeduction::ResourceUsageService.charge(company: company, resource_type: :employee)
    CompanyCreditDeduction::ResourceUsageService.charge(company: other, resource_type: :customer)

    described_class.new.perform

    expect(wallet.reload.main_credit_balance).to eq(500 - RESOURCE_USAGE_RATES[:employee])
    expect(other.company_wallet.reload.main_credit_balance).to eq(500 - RESOURCE_USAGE_RATES[:customer])
  end

  it "does not settle while another run holds the settlement lock" do
    wallet.add_to!(balance: :main, amount: 500)
    CompanyCreditDeduction::ResourceUsageService.charge(company: company, resource_type: :employee)

    acquired = nil
    CompanyWallet.with_resource_settlement_lock do
      acquired = true
      described_class.new.perform
    end

    expect(acquired).to be true
    expect(wallet.reload.main_credit_balance).to eq(500)
    expect(wallet.pending_resource_total).to eq(RESOURCE_USAGE_RATES[:employee])
  end

  it "continues past a company whose record vanished from the pending set" do
    wallet.add_to!(balance: :main, amount: 500)
    CompanyCreditDeduction::ResourceUsageService.charge(company: company, resource_type: :employee)
    CompanyWallet.add_pending_resource_company(SecureRandom.uuid)

    expect { described_class.new.perform }.not_to raise_error
    expect(wallet.reload.main_credit_balance).to eq(500 - RESOURCE_USAGE_RATES[:employee])
  end
end
