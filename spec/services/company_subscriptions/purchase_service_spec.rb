# frozen_string_literal: true

require "rails_helper"

RSpec.describe CompanySubscriptions::PurchaseService do
  include ActiveSupport::Testing::TimeHelpers

  let(:company) { create(:company, :without_signup_promo, country: :us, currency: :usd) }
  let(:payment_method) { create(:company_payment_method, :mock_qr) }
  let(:gateway_double) do
    instance_double(Payments::MockQrGateway,
      call: { success: true, gateway_payload: { qr_string: "QR-123" } })
  end

  before do
    allow(Payments::MockQrGateway).to receive(:new).and_return(gateway_double)
  end

  def purchase(plan_code: :monthly, method: payment_method, company: self.company)
    described_class.new(
      company: company,
      user: company.user,
      plan_code: plan_code,
      company_payment_method: method
    ).call
  end

  describe ".call" do
    it "creates the purchase chain and returns a QR result" do
      result = nil
      expect {
        result = purchase
      }.to change(CompanyOrder, :count).by(1)
        .and change(CompanyInvoice, :count).by(1)
        .and change(CompanySubscription, :count).by(1)
        .and change(CompanyTransaction, :count).by(1)

      order = CompanyOrder.last
      subscription = CompanySubscription.last

      expect(result.gateway_type).to eq("qr")
      expect(result.qr_string).to eq("QR-123")
      expect(result.company_subscription).to eq(subscription)

      expect(order).to be_kind_subscription
      expect(order.plan_code).to eq("monthly")
      expect(order.money_amount_cents).to eq(500)
      expect(order.credit_amount).to eq(600_000)
      expect(order.duration_days).to eq(30)
      expect(order.discount_basis_points).to eq(2_000)

      expect(subscription).to be_status_pending
      expect(subscription.money_amount_cents).to eq(500)
      expect(subscription.credit_amount).to eq(600_000)
      expect(subscription.starts_at).to be_present
      expect(subscription.auto_renew).to be(true)
      expect(subscription.expiration_date).to eq(subscription.starts_at + 30.days)
      expect(subscription.company_order).to eq(order)

      transaction = CompanyTransaction.last
      expect(transaction).to be_pending
      expect(transaction.gateway_reference).to start_with("SUBSCRIPTION_")
      expect(transaction.money_amount_cents).to eq(500)
    end

    it "uses the VN plan snapshot" do
      vn_company = create(:company, :without_signup_promo, country: :vn, currency: :vnd)
      vn_method = create(:company_payment_method, :mock_qr)

      result = purchase(company: vn_company, method: vn_method)

      subscription = result.company_subscription.reload
      expect(subscription.country).to eq("vn")
      expect(subscription.currency).to eq("vnd")
      expect(subscription.base_money_amount_cents).to eq(10_000_000)
      expect(subscription.money_amount_cents).to eq(10_000_000)
      expect(subscription.base_credit_amount).to eq(400_000)
      expect(subscription.credit_amount).to eq(480_000)
    end

    it "starts a new plan after the current queue tail" do
      active = create(:company_subscription, :active, company: company)

      purchase

      expect(CompanySubscription.last.starts_at).to eq(active.expiration_date)
    end

    it "rejects a disabled longer plan without creating records" do
      expect {
        expect { purchase(plan_code: :quarterly) }
          .to raise_error(described_class::Error, "This subscription plan is not available")
      }.not_to change(CompanyOrder, :count)
    end

    it "rejects an unknown plan without creating records" do
      expect {
        expect { purchase(plan_code: :annual) }
          .to raise_error(described_class::Error, "This subscription plan is not available")
      }.not_to change(CompanyOrder, :count)
    end

    it "rejects a blank plan code without creating records" do
      expect {
        expect { purchase(plan_code: nil) }
          .to raise_error(described_class::Error, "This subscription plan is not available")
      }.not_to change(CompanyOrder, :count)
    end

    it "rolls back the whole chain when the gateway fails" do
      failing_gateway = instance_double(Payments::MockQrGateway,
        call: { success: false, error: "gateway down" })
      allow(Payments::MockQrGateway).to receive(:new).and_return(failing_gateway)
      orders_before = CompanyOrder.count
      subscriptions_before = CompanySubscription.count

      expect { purchase }.to raise_error(described_class::Error, /gateway down/i)

      expect(CompanyOrder.count).to eq(orders_before)
      expect(CompanySubscription.count).to eq(subscriptions_before)
    end

    it "returns a redirect result when the gateway uses a redirect" do
      redirect_gateway = instance_double(Payments::MockQrGateway,
        call: { success: true, gateway_payload: { redirect_url: "https://example.test/pay" } })
      allow(Payments::MockQrGateway).to receive(:new).and_return(redirect_gateway)

      result = purchase

      expect(result.gateway_type).to eq("redirect")
      expect(result.redirect_url).to eq("https://example.test/pay")
    end
  end
end
