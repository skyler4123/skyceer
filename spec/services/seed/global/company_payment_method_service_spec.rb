require "rails_helper"

RSpec.describe Seed::Global::CompanyPaymentMethodService do
  describe "ALL_RECORDS" do
    it "includes base billing payment methods" do
      codes = described_class::ALL_RECORDS.map { |r| r[:code] }
      expect(codes).to include("CASH", "WALLET_AUTO_DEBIT", "STRIPE_GATEWAY", "VIETQR_GATEWAY")
    end

    it "includes mock billing payment methods in test environment" do
      codes = described_class::ALL_RECORDS.map { |r| r[:code] }
      expect(codes).to include("QR_BANK_TRANSFER", "REDIRECT_SESSION")
    end
  end

  describe ".ensure_all!" do
    it "creates CompanyPaymentMethod records" do
      expect { described_class.ensure_all! }
        .to change(CompanyPaymentMethod, :count).by(6) # 4 base + 2 mock
    end
  end
end
