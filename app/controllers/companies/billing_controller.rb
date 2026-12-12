# frozen_string_literal: true

# Companies::BillingController — Billing dashboard.
# Shell-first GET /companies/:id/billing: HTML shell + JSON with wallet snapshot
# (main/promo from CompanyWallet, app/models/company_wallet.rb) and
# credit purchase history CompanyOrder → CompanyInvoice → CompanyTransactions.
# PATCH /companies/:id/billing/cancel_auto_renewal (owner only) turns off the
# active plan's auto_renew flag via CompanySubscriptions::CancelAutoRenewalService;
# the current plan, its credits and any already-paid scheduled plan are untouched.
# Serves Stimulus: companies--billing--show (app/javascript/controllers/companies/billing/show_controller.js)
# Top-ups flow via CompanyOrder#complete! → wallet.add_credits!,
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
            subscription_auto_renew: subscription&.auto_renew || false,
            viewer_is_company_owner: current_user&.system_role_company_owner? || false,
            currency: current_company.currency
          },
          orders: orders.map { |o| format_order(o) }
        }
      end
    end
  end

  # Owner-only: turn off auto-renewal for the next term. The current plan
  # stays active until its expiration_date; nothing is refunded or shortened.
  def cancel_auto_renewal
    unless current_user&.system_role_company_owner?
      return render json: { success: false, errors: [ "Only the company owner can cancel auto-renewal" ] }, status: :forbidden
    end

    subscription = CompanySubscriptions::CancelAutoRenewalService.new(company: current_company).call
    message = if subscription.saved_change_to_auto_renew?
      "Auto-renewal cancelled. Your current plan stays active until #{subscription.expiration_date.to_date.iso8601} and its credits stay usable until then."
    else
      "Auto-renewal is already off. Your current plan stays active until #{subscription.expiration_date.to_date.iso8601}."
    end

    render json: {
      success: true,
      message: message,
      subscription_auto_renew: subscription.auto_renew,
      subscription_expires_at: subscription.expiration_date
    }
  rescue CompanySubscriptions::CancelAutoRenewalService::Error => e
    render json: { success: false, errors: [ e.message ] }, status: :unprocessable_content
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
