require "rails_helper"

RSpec.describe Seed::Global::PaymentMethodService do
  describe "ALL_PAYMENT_METHODS" do
    it "includes base payment methods" do
      codes = described_class::ALL_PAYMENT_METHODS.map { |pm| pm[:code] }
      expect(codes).to include("CASH", "STRIPE", "VIETQR", "EXTERNAL_QR")
    end

    it "includes mock payment methods in test environment" do
      codes = described_class::ALL_PAYMENT_METHODS.map { |pm| pm[:code] }
      expect(codes).to include("MOCK_QR", "MOCK_REDIRECT")
    end
  end

  describe ".ensure_all!" do
    it "creates PaymentMethod records per country" do
      expect { described_class.ensure_all! }
        .to change(PaymentMethod, :count).by(12) # 6 methods x 2 countries
    end
  end
end

RSpec.describe "GATEWAY_STRATEGIES" do
  it "includes mock strategies in test environment" do
    expect(GATEWAY_STRATEGIES).to include(:mock_qr_gateway, :mock_redirect_gateway)
  end

  it "includes base strategies" do
    expect(GATEWAY_STRATEGIES).to include(:cash, :wallet_auto_debit, :external_qr, :stripe_gateway, :viet_qr_gateway)
  end
end
