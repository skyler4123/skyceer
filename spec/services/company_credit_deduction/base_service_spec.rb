# frozen_string_literal: true

require "rails_helper"

RSpec.describe CompanyCreditDeduction::BaseService do
  let(:company) { create(:company, :without_signup_promo) }
  let(:wallet) { company.company_wallet }

  # Concrete subclass — the epic base is exercised through a real implementation.
  # Explicit cost 2 keeps the balance scenarios small; the default rate lookup
  # is covered by its own example below.
  let(:service_class) do
    Class.new(described_class) do
      def action_type = "employee"
      def description = "Employee created"
      def cost = 2
    end
  end

  describe ".call" do
    it "deducts from the promo balance first when it covers the cost" do
      wallet.add_to!(balance: :promo, amount: 50)
      wallet.add_to!(balance: :main, amount: 100)

      expect { service_class.call(company: company) }.to change(wallet, :promo_credit_balance).by(-2)

      expect(wallet.reload.promo_credit_balance).to eq(48)
      expect(wallet.main_credit_balance).to eq(100)
    end

    it "deducts the remainder from main when promo cannot cover the cost" do
      wallet.add_to!(balance: :promo, amount: 1)
      wallet.add_to!(balance: :main, amount: 100)

      service_class.call(company: company)

      expect(wallet.reload.promo_credit_balance).to eq(0)
      expect(wallet.main_credit_balance).to eq(99)
    end

    it "deducts fully from main when promo is empty" do
      wallet.add_to!(balance: :main, amount: 100)

      service_class.call(company: company)

      expect(wallet.reload.promo_credit_balance).to eq(0)
      expect(wallet.main_credit_balance).to eq(98)
    end

    it "allows main to go negative when the total balance cannot cover the cost" do
      allow(Rails.logger).to receive(:warn)

      service_class.call(company: company)

      expect(wallet.reload.main_credit_balance).to eq(-2)
      expect(company.reload.workflow_status).to eq("suspend")
      expect(Rails.logger).not_to have_received(:warn).with(/deduction while negative/)
    end

    it "logs and rechecks the status when a deduction starts from a negative balance" do
      wallet.update_columns(main_credit_balance: -2)
      allow(Rails.logger).to receive(:warn)

      service_class.call(company: company)

      expect(wallet.reload.main_credit_balance).to eq(-4)
      expect(company.reload.workflow_status).to eq("suspend")
      expect(Rails.logger).to have_received(:warn).with(
        /deduction while negative.*company=#{company.id}.*action=employee.*balance_before=-2.*cost=2.*balance_after=-4/
      )
    end

    it "resolves the default cost from RESOURCE_USAGE_RATES" do
      wallet.add_to!(balance: :main, amount: 500)
      default_cost_service = Class.new(described_class) do
        def action_type = "employee"
      end

      default_cost_service.call(company: company)

      expect(wallet.reload.main_credit_balance).to eq(500 - RESOURCE_USAGE_RATES[:employee])
    end

    it "records credit usage via the Kredis counter" do
      wallet.add_to!(balance: :main, amount: 100)

      service_class.call(company: company)

      expect(company.credit_usage_delta).to eq(2)
    end

    it "is a no-op when the cost is zero" do
      free_service = Class.new(described_class) do
        def action_type = "not_in_rates"
      end

      expect { free_service.call(company: company) }
        .not_to change(CompanyWalletLog, :count)
      expect(company.credit_usage_delta).to eq(0)
    end

    it "is a no-op when the company has no wallet" do
      wallet.destroy!
      company.reload

      expect { service_class.call(company: company) }
        .not_to change(CompanyWalletLog, :count)
    end

    it "lets subclasses control whether the deduction runs" do
      wallet.add_to!(balance: :main, amount: 100)
      guarded_service = Class.new(described_class) do
        def action_type = "employee"
        def should_run? = false
      end

      guarded_service.call(company: company)

      expect(wallet.reload.main_credit_balance).to eq(100)
      expect(company.credit_usage_delta).to eq(0)
    end

    it "writes one audit log row per balance touched" do
      wallet.add_to!(balance: :promo, amount: 1)
      wallet.add_to!(balance: :main, amount: 5)

      expect { service_class.call(company: company) }
        .to change(CompanyWalletLog, :count).by(2)

      expect(CompanyWalletLog.order(:created_at, :id).last(2).pluck(:balance_type)).to eq(%w[promo main])
    end
  end

  describe "plan credits" do
    let(:company) { create(:company, :without_signup_promo, country: :us, currency: :usd) }
    let(:wallet) { company.company_wallet }

    it "deducts plan credits before promo and main" do
      subscription = create(:company_subscription, :active, company: company)
      wallet.add_to!(balance: :subscription, amount: 100)
      wallet.add_to!(balance: :promo, amount: 50)
      wallet.add_to!(balance: :main, amount: 100)

      service_class.call(company: company)

      expect(wallet.reload.subscription_credit_balance).to eq(98)
      expect(wallet.promo_credit_balance).to eq(50)
      expect(wallet.main_credit_balance).to eq(100)
      expect(CompanyWalletLog.last.balance_type).to eq("subscription")
      expect(CompanyWalletLog.last.source).to eq(subscription)
    end

    it "falls through to promo when plan credits are partial" do
      create(:company_subscription, :active, company: company)
      wallet.add_to!(balance: :subscription, amount: 1)
      wallet.add_to!(balance: :promo, amount: 50)
      wallet.add_to!(balance: :main, amount: 100)

      service_class.call(company: company)

      expect(wallet.reload.subscription_credit_balance).to eq(0)
      expect(wallet.promo_credit_balance).to eq(49)
      expect(wallet.main_credit_balance).to eq(100)
    end

    it "skips an expired plan even before Auto Balance closes it" do
      create(:company_subscription, :active, company: company,
        starts_at: 31.days.ago, expiration_date: 1.minute.ago)
      wallet.add_to!(balance: :subscription, amount: 100)
      wallet.add_to!(balance: :promo, amount: 50)
      wallet.add_to!(balance: :main, amount: 100)

      service_class.call(company: company)

      expect(wallet.reload.subscription_credit_balance).to eq(100)
      expect(wallet.promo_credit_balance).to eq(48)
      expect(wallet.main_credit_balance).to eq(100)
    end

    it "does not let an expired plan mask an empty promo and main balance" do
      create(:company_subscription, :active, company: company,
        starts_at: 31.days.ago, expiration_date: 1.minute.ago)
      wallet.add_to!(balance: :subscription, amount: 100)

      service_class.call(company: company)

      expect(wallet.reload.subscription_credit_balance).to eq(100)
      expect(wallet.main_credit_balance).to eq(-2)
      expect(company.reload.workflow_status).to eq("suspend")
    end

    it "does not use a scheduled plan" do
      create(:company_subscription, :scheduled, company: company)
      wallet.add_to!(balance: :subscription, amount: 100)
      wallet.add_to!(balance: :promo, amount: 50)
      wallet.add_to!(balance: :main, amount: 100)

      service_class.call(company: company)

      expect(wallet.reload.subscription_credit_balance).to eq(100)
      expect(wallet.promo_credit_balance).to eq(48)
      expect(wallet.main_credit_balance).to eq(100)
    end

    it "uses plan, promo, and main in order when the cost spans all three" do
      costly_service = Class.new(described_class) do
        def action_type = "employee"
        def cost = 4
      end

      create(:company_subscription, :active, company: company)
      wallet.add_to!(balance: :subscription, amount: 1)
      wallet.add_to!(balance: :promo, amount: 1)
      wallet.add_to!(balance: :main, amount: 10)

      costly_service.call(company: company)

      expect(wallet.reload.subscription_credit_balance).to eq(0)
      expect(wallet.promo_credit_balance).to eq(0)
      expect(wallet.main_credit_balance).to eq(8)
    end
  end
end
