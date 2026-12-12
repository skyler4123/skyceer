# frozen_string_literal: true

# PurchaseService — one responsibility: create the paid-plan purchase chain
# (CompanyOrder → CompanyInvoice → CompanyTransaction → CompanySubscription)
# and initiate the gateway. The subscription stays pending until the payment
# webhook completes the transaction; CompanyOrder#complete! then hands it to
# PaymentService.
#
# There is intentionally no controller or route in this release. The service is
# the internal entry point for console/seeds/specs and the future self-serve UI.
module CompanySubscriptions
  class PurchaseService
    Error = Class.new(StandardError)

    Result = Struct.new(
      :gateway_type, :qr_string, :redirect_url, :company_subscription,
      keyword_init: true
    )

    def initialize(company:, user:, plan_code:, company_payment_method:, redirect_url: nil)
      @company = company
      @user = user
      @plan_code = plan_code.to_s.to_sym
      @company_payment_method = company_payment_method
      @redirect_url = redirect_url
    end

    def call
      plan = CompanySubscription.plan_definition(country: @company.country, plan_code: @plan_code)
      unless plan && plan[:enabled]
        raise Error, "This subscription plan is not available"
      end

      base_money_cents = plan[:base_money_amount_cents]
      base_credit_amount = plan[:base_credit_amount]
      discount_basis_points = plan[:discount_basis_points]
      credit_amount = CompanySubscription.granted_credit_amount(base_credit_amount, discount_basis_points)

      now = Time.current
      starts_at = QueueService.new(company: @company, now: now).next_start_at
      result = nil

      @company.with_lock do
        order = CompanyOrder.create!(
          company: @company,
          user: @user,
          kind: :subscription,
          plan_code: @plan_code,
          duration_days: plan[:duration_days],
          discount_basis_points: discount_basis_points,
          base_money_amount_cents: base_money_cents,
          base_credit_amount: base_credit_amount,
          money_amount_cents: base_money_cents,
          credit_amount: credit_amount,
          currency: @company.currency
        )

        invoice = CompanyInvoice.create!(
          company: @company,
          company_order: order,
          money_amount_cents: base_money_cents,
          credit_amount: credit_amount,
          currency: @company.currency
        )

        subscription = CompanySubscription.create!(
          company: @company,
          company_order: order,
          plan_code: @plan_code,
          duration_days: plan[:duration_days],
          base_money_amount_cents: base_money_cents,
          money_amount_cents: base_money_cents,
          base_credit_amount: base_credit_amount,
          credit_amount: credit_amount,
          discount_basis_points: discount_basis_points,
          currency: @company.currency,
          country: @company.country,
          starts_at: starts_at,
          expiration_date: starts_at + plan[:duration_days].days,
          # Stored renewal intent: the owner can turn this off in System →
          # Billing (Companies::BillingController#cancel_auto_renewal). The
          # renewal charge itself ships with the self-serve purchase surface.
          auto_renew: true,
          status: :pending
        )

        transaction = CompanyTransaction.create!(
          company: @company,
          company_invoice: invoice,
          company_payment_method: @company_payment_method,
          transaction_type: :payment,
          money_amount_cents: base_money_cents,
          currency: @company.currency,
          status: :pending,
          gateway_reference: "SUBSCRIPTION_#{SecureRandom.hex(16)}",
          gateway_payload: {}
        )

        Payments::InitiateService.new(transaction: transaction, redirect_url: @redirect_url).call

        transaction.reload
        payload = transaction.gateway_payload || {}
        result =
          if payload["redirect_url"].present?
            Result.new(gateway_type: "redirect", redirect_url: payload["redirect_url"], company_subscription: subscription)
          elsif payload["qr_string"].present?
            Result.new(gateway_type: "qr", qr_string: payload["qr_string"], company_subscription: subscription)
          else
            Result.new(gateway_type: "unknown", company_subscription: subscription)
          end
      end

      result
    rescue TopUps::Error => e
      raise Error, e.message
    end
  end
end
