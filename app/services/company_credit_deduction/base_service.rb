# frozen_string_literal: true

# CompanyCreditDeduction::BaseService — the epic credit-deduction service.
#
# CONTROLLER-ONLY. This service must never be called from a background job,
# import, or seed. Background jobs are free-credit: they may
# grant credits (top-ups, promo campaigns) and drain usage counters, but they
# must not take credits out of a wallet. The caller is
# Companies::CreditDeductionConcern's after_action DSL; controllers declare the
# service per action and never deduct inline. Sole exception:
# CompanyCreditDeduction::StorageUsageService, driven by
# Storage::CounterService from CounterUsageJob (daily storage rent).
#
# One purpose: move credits out of the company wallet for a single controller
# action and meter the usage. Subclasses represent ONE place/controller action
# (e.g. CompanyCreditDeduction::Companies::Dashboards::IndexService) because the
# deduction rules can differ between places even for the same action type
# (cost, description, guards).
#
# Deduction priority: plan credits first (only while the active plan is
# unexpired), then the promo balance, then main absorbs the remainder. Plan and
# promo are clamped atomically so concurrent deductions cannot drive them
# negative; main may go negative when the balance is insufficient. The service
# never raises for a low balance. If the balance was already negative before the
# deduction, it logs a warning and rechecks workflow_status.
module CompanyCreditDeduction
  class BaseService
    def self.call(company:, **kwargs)
      new(company: company, **kwargs).call
    end

    def initialize(company:, **kwargs)
      @company = company
    end

    def call
      return unless should_run?
      return if cost.zero?

      wallet = @company.company_wallet
      return unless wallet

      deduct(wallet, cost)
      @company.record_credit_usage!(cost)
      true
    end

    private

    # -- Subclass contract -----------------------------------------------------

    # String key mirrored in CREDIT_USAGE_RATES and CompanyUsageLog.action_type.
    def action_type
      raise NotImplementedError, "#{self.class} must implement #action_type"
    end

    # Human-readable description stored on wallet audit logs.
    def description
      action_type.to_s.tr("_", " ")
    end

    # Credit cost — resolved from CREDIT_USAGE_RATES by default; subclasses
    # can override for place-specific pricing.
    def cost
      CREDIT_USAGE_RATES.fetch(action_type.to_sym, 0)
    end

    # Subclasses can guard the deduction (e.g. only for JSON requests,
    # only when a feature is enabled).
    def should_run?
      @company.present?
    end

    # -- Deduction core --------------------------------------------------------

    def deduct(wallet, amount)
      was_negative = false

      wallet.with_lock do
        was_negative = wallet.total_credit_balance.negative?

        remaining = deduct_plan(wallet, amount)
        remaining = deduct_from_balance(wallet, :promo, remaining) if remaining.positive?
        if remaining.positive?
          wallet.deduct_from!(
            balance: :main, amount: remaining,
            source: @company, description: description, action_type: action_type
          )
        end
      end

      sync_status_past_an_expired_plan(wallet)

      return unless was_negative

      balance_after = wallet.total_credit_balance
      Rails.logger.warn(
        "[CompanyCreditDeduction] deduction while negative " \
        "company=#{@company.id} action=#{action_type} " \
        "balance_before=#{wallet.total_credit_balance + amount} cost=#{amount} balance_after=#{balance_after}"
      )
      @company.sync_credit_status!(total_credit_balance: balance_after)
    end

    # An expired plan may still be in the wallet bucket until Auto Balance
    # closes it. Never let that stale number mask an empty promo/main balance:
    # the effective total for the status is main + promo.
    def sync_status_past_an_expired_plan(wallet)
      subscription = @company.active_company_subscription
      return unless subscription.present? && !subscription.live?
      return unless wallet.subscription_credit_balance.positive?

      @company.sync_credit_status!(
        total_credit_balance: wallet.total_credit_balance - wallet.subscription_credit_balance
      )
    end

    # Plan credits expire, so they are spent before promo and main. An expired
    # plan is skipped even when the Auto Balance job has not closed it yet.
    def deduct_plan(wallet, amount)
      return amount if amount.zero?

      subscription = @company.active_company_subscription
      return amount unless subscription&.live?

      taken = wallet.deduct_up_to!(
        balance: :subscription, amount: amount,
        source: subscription, description: description, action_type: action_type
      )
      amount - taken
    end

    # Drains as much as possible from one non-main balance; returns the
    # remaining amount. The wallet clamps the taken amount under its row lock.
    def deduct_from_balance(wallet, balance, amount)
      return amount if amount.zero?

      taken = wallet.deduct_up_to!(
        balance: balance, amount: amount,
        source: @company, description: description, action_type: action_type
      )
      amount - taken
    end
  end
end
