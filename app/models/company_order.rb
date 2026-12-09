# frozen_string_literal: true

# CompanyOrder — Atomic purpose: capture the credit-purchase deal (money tier or
# subscription plan → credits) with a rate snapshot.
#
# Why it exists: the order records what the company bought and at what rate, so a
# later rate change cannot rewrite the deal; it never mutates the wallet directly.
# How it works: state changes ONLY through the chain — when its CompanyInvoice
# becomes paid, the invoice calls #complete!, which credits the company wallet.
# Subscription orders snapshot the plan fields and route #complete! through
# CompanySubscriptions::PaymentService (activate now or schedule later).
# credits_per_cent exposes the derived rate snapshot.
# Main associations: belongs_to :company, :user (required); has_one
# :company_invoice, :company_subscription (dependent: :destroy).
class CompanyOrder < ApplicationRecord
  attribute :permission_resource_name, :string, default: -> { self.name }

  enum :currency, CURRENCIE_CODES, prefix: true, default: :usd
  enum :kind, { top_up: 0, subscription: 1 }, prefix: true, default: :top_up
  enum :plan_code, COMPANY_SUBSCRIPTION_PLAN_CODES, prefix: true
  enum :lifecycle_status, LIFECYCLE_STATUS, prefix: true, default: :active
  enum :workflow_status, WORKFLOW_STATUS, prefix: true, default: :pending
  belongs_to :company
  belongs_to :user
  has_one :company_invoice, dependent: :destroy
  has_one :company_subscription, dependent: :destroy

  validates :money_amount_cents, :credit_amount,
    presence: true, numericality: { only_integer: true, greater_than: 0 }
  validates :plan_code, :duration_days, :discount_basis_points,
    :base_money_amount_cents, :base_credit_amount,
    presence: true, if: :kind_subscription?
  validate :rate_tier_must_exist

  # Credits delivered per cent of money paid (derived rate snapshot).
  def credits_per_cent
    money_amount_cents.to_i.zero? ? 0 : credit_amount / money_amount_cents
  end

  # Called by CompanyInvoice#complete_order_if_paid! — idempotent.
  def complete!
    return if %w[completed cancelled failed].include?(workflow_status)

    transaction do
      if kind_subscription? && company_subscription.blank?
        raise ActiveRecord::RecordNotFound, "Subscription order #{id} has no subscription"
      end

      wallet = company.company_wallet
      wallet.update!(walletable: self)

      if kind_subscription?
        CompanySubscriptions::PaymentService.new(subscription: company_subscription).call
      else
        wallet.add_credits!(amount: credit_amount, source: self, description: "Credits purchased via order #{id}")
      end

      update!(workflow_status: :completed)
    end
  end

  private

  def rate_tier_must_exist
    return unless company.present? && money_amount_cents.present?

    kind_subscription? ? validate_subscription_plan : validate_top_up_rate
  end

  def validate_subscription_plan
    plan = CompanySubscription.plan_definition(country: company.country, plan_code: plan_code)
    if plan.blank?
      errors.add(:plan_code, "is not an available subscription plan for this country")
      return
    end

    unless plan[:enabled]
      errors.add(:plan_code, "is not enabled")
      return
    end

    errors.add(:duration_days, "does not match the plan") if duration_days != plan[:duration_days]
    errors.add(:base_money_amount_cents, "does not match the plan") if base_money_amount_cents != plan[:base_money_amount_cents]
    errors.add(:base_credit_amount, "does not match the plan") if base_credit_amount != plan[:base_credit_amount]
    errors.add(:discount_basis_points, "does not match the plan") if discount_basis_points != plan[:discount_basis_points]
    errors.add(:money_amount_cents, "must equal the plan price") if money_amount_cents != plan[:base_money_amount_cents]

    expected_credits = CompanySubscription.granted_credit_amount(
      plan[:base_credit_amount], plan[:discount_basis_points]
    )
    return if credit_amount == expected_credits

    errors.add(:credit_amount, "does not match the plan (#{expected_credits} credits expected)")
  end

  def validate_top_up_rate
    rates = CREDIT_RATES[company.country.to_sym]
    unless rates&.key?(money_amount_cents)
      errors.add(:money_amount_cents, "is not an available credit rate tier")
      return
    end

    expected = rates[money_amount_cents]
    return if credit_amount == expected

    errors.add(:credit_amount, "does not match the rate tier (#{expected} credits expected)")
  end
end
