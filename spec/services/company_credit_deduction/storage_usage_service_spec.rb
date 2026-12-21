# frozen_string_literal: true

require "rails_helper"

RSpec.describe CompanyCreditDeduction::StorageUsageService do
  # Pin US: the subscription factory carries US plan amounts, while the
  # company factory rolls a random country (us/vn) — a vn roll makes the
  # :active subscription examples fail plan validation intermittently.
  let(:company) { create(:company, :without_signup_promo, country: :us, currency: :usd) }
  let(:wallet) { company.company_wallet }

  describe "success" do
    it "deducts promo first, then main, for the explicit cost and meters usage" do
      wallet.add_to!(balance: :promo, amount: 10)
      wallet.add_to!(balance: :main, amount: 100)

      result = described_class.call(company: company, cost: 25)

      expect(result).to be(true)
      expect(wallet.reload.promo_credit_balance).to eq(0)
      expect(wallet.main_credit_balance).to eq(85)
      expect(company.credit_usage_delta).to eq(25)
      expect(CompanyWalletLog.order(:created_at, :id).last.description).to eq("Storage usage")
    end

    it "deducts a live plan balance before promo and main" do
      create(:company_subscription, :active, company: company)
      wallet.add_to!(balance: :subscription, amount: 100)
      wallet.add_to!(balance: :promo, amount: 50)

      described_class.call(company: company, cost: 25)

      expect(wallet.reload.subscription_credit_balance).to eq(75)
      expect(wallet.promo_credit_balance).to eq(50)
    end
  end

  describe "failures" do
    it "is a no-op when the cost is zero" do
      wallet.add_to!(balance: :promo, amount: 100)

      expect { described_class.call(company: company, cost: 0) }
        .not_to change(CompanyWalletLog, :count)
      expect(company.credit_usage_delta).to eq(0)
    end

    it "skips an expired plan bucket and falls through to promo" do
      create(:company_subscription, :active, company: company,
        starts_at: 31.days.ago, expiration_date: 1.minute.ago)
      wallet.add_to!(balance: :subscription, amount: 100)
      wallet.add_to!(balance: :promo, amount: 50)
      wallet.add_to!(balance: :main, amount: 100)

      described_class.call(company: company, cost: 25)

      expect(wallet.reload.subscription_credit_balance).to eq(100)
      expect(wallet.promo_credit_balance).to eq(25)
      expect(wallet.main_credit_balance).to eq(100)
    end

    it "is a no-op when the company has no wallet" do
      wallet.destroy!
      company.reload

      expect { described_class.call(company: company, cost: 25) }
        .not_to change(CompanyWalletLog, :count)
    end
  end
end
