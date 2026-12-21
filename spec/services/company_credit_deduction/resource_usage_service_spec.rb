# frozen_string_literal: true

require "rails_helper"

RSpec.describe CompanyCreditDeduction::ResourceUsageService do
  let(:company) { create(:company, :without_signup_promo) }
  let(:wallet) { company.company_wallet }

  def clear_pending!
    CompanyCreditDeduction::ResourceUsageService::CHARGEABLE_TYPES.each do |type|
      wallet.claim_resource_usage!(type)
    end
    wallet.refresh_resource_pending_membership
  end

  before { clear_pending! }

  describe ".charge" do
    it "increments the pending counter for the resource type by its rate" do
      expect { described_class.charge(company: company, resource_type: :employee) }
        .to change { wallet.pending_resource_credits(:employee) }
        .by(RESOURCE_USAGE_RATES[:employee])
    end

    it "adds the company to the pending-companies set" do
      described_class.charge(company: company, resource_type: :customer)

      expect(CompanyWallet.pending_resource_company_ids).to include(company.id)
    end

    it "is a no-op for an unpriced resource type" do
      expect { described_class.charge(company: company, resource_type: :order) }
        .not_to change(wallet, :pending_resource_total)
    end

    it "is a no-op when the company has no wallet" do
      wallet.destroy!
      company.reload

      expect { described_class.charge(company: company, resource_type: :employee) }
        .not_to raise_error
    end

    it "charges suspended companies too (friendly policy, no status check)" do
      expect(company.reload.workflow_status).to eq("suspend")

      expect { described_class.charge(company: company, resource_type: :branch) }
        .to change { wallet.pending_resource_credits(:branch) }
        .by(RESOURCE_USAGE_RATES[:branch])
    end

    it "never raises when the pending counter write fails" do
      allow_any_instance_of(CompanyWallet).to receive(:charge_resource_usage!).and_raise(Redis::BaseConnectionError, "down")

      expect { described_class.charge(company: company, resource_type: :employee) }
        .not_to raise_error
    end

    it "records an opt-in usage log row while the logging window is active" do
      wallet.enable_usage_logging!
      source = create(:employee, company: company)

      expect(wallet.company_usage_logs.reload.where(action_type: "employee")).to exist
      expect(wallet.company_usage_logs.last.source).to eq(source)
      expect(wallet.company_usage_logs.last.change_amount).to eq(-RESOURCE_USAGE_RATES[:employee])
    end
  end

  describe ".charge_bulk" do
    it "increments pending by count × rate in one charge" do
      expect { described_class.charge_bulk(company: company, resource_type: :customer, count: 3) }
        .to change { wallet.pending_resource_credits(:customer) }
        .by(3 * RESOURCE_USAGE_RATES[:customer])
    end

    it "is a no-op for a zero count" do
      expect { described_class.charge_bulk(company: company, resource_type: :customer, count: 0) }
        .not_to change(wallet, :pending_resource_total)
    end
  end

  describe ".without_charging" do
    it "suppresses charges inside the block and restores them afterwards" do
      branch = create(:branch, company: company)
      clear_pending!

      described_class.without_charging do
        expect { create(:employee, company: company, branch: branch) }
          .not_to change(wallet, :pending_resource_total)
      end

      expect { create(:employee, company: company, branch: branch) }
        .to change(wallet, :pending_resource_total)
        .by(RESOURCE_USAGE_RATES[:employee])
    end
  end
end
