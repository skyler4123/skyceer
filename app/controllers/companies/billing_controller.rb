# frozen_string_literal: true

# Companies::BillingController — Billing dashboard (read-only).
# Shell-first GET /companies/:id/billing: HTML shell + JSON with wallet snapshot
# (main/promo from CompanyWallet, app/models/company_wallet.rb) and
# credit purchase history CompanyOrder → CompanyInvoice → CompanyTransactions.
# No mutations here — top-ups flow via CompanyOrder#complete! → wallet.add_credits!,
# deductions via CompanyCreditDeduction::* after_action (see docs/CREDIT_DEDUCTION.md).
class Companies::BillingController < Companies::ApplicationController
  # Read-only billing stays available so a suspended company can inspect its
  # balance and purchase history while recovering.
  skip_before_action :block_suspended_company

  def show
    respond_to do |format|
      format.html { render html: "", layout: true }
      format.json do
        orders = current_company.company_orders.includes(:company_invoice, :company_subscription).order(created_at: :desc)
        subscription = current_company.company_subscriptions.status_active.order(:starts_at).last
        render json: {
          wallet: {
            main_credit_balance: current_company.company_wallet&.main_credit_balance || 0,
            promo_credit_balance: current_company.company_wallet&.promo_credit_balance || 0,
            subscription_credit_balance: current_company.company_wallet&.subscription_credit_balance || 0,
            subscription_expires_at: subscription&.expiration_date,
            subscription_plan_code: subscription&.plan_code,
            currency: current_company.currency
          },
          orders: orders.map { |o| format_order(o) }
        }
      end
    end
  end

  private

  def format_order(order)
    invoice = order.company_invoice
    subscription = order.company_subscription
    order.as_json(only: %i[
      id money_amount_cents credit_amount currency workflow_status created_at
      kind plan_code duration_days
    ]).merge(
      invoice: invoice && {
        id: invoice.id,
        invoice_number: invoice.invoice_number,
        payment_status: invoice.payment_status,
        transactions: invoice.company_transactions.includes(:company_payment_method).map { |t|
          t.as_json(only: %i[id money_amount_cents status gateway_reference created_at]).merge(
            company_payment_method: t.company_payment_method&.name
          )
        }
      },
      subscription: subscription && subscription.as_json(only: %i[id status starts_at expiration_date])
    )
  end
end
