# frozen_string_literal: true

# CompanyCreditDeduction::BaseService — the epic credit-deduction service.
#
# Credit OUT has exactly two paths (docs/CREDIT_DEDUCTION.md):
#   1. Storage Usage — live daily deduction (StorageUsageService, driven by
#      Storage::CounterService from CounterUsageJob). The job exception.
#   2. Resource Usage settlement — CompanyResourceUsageSettlementJob drains
#      credit_cache pending counters via ResourceSettlementService, which
#      calls .deduct_amount below.
# No other background job, import, or seed may deduct. Subclasses represent
# ONE explicit-cost deduction (storage); Resource Usage goes through
# .deduct_amount with an aggregated amount.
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

    # Aggregated deduction entry point for the Resource Usage settlement job:
    # deducts `amount` in one wallet lock (plan → promo → main), writing one
    # CompanyWalletLog per bucket touched, carrying `metadata` (settlement
    # breakdown). Does NOT record credit_usage — settlement writes the daily /
    # monthly usage rows itself.
    def self.deduct_amount(company:, amount:, description:, action_type:, source: nil, metadata: nil)
      new(company: company).deduct_from_wallet(
        amount: amount, description: description, action_type: action_type, source: source, metadata: metadata
      )
    end

    def initialize(company:, **kwargs)
      @company = company
    end

    def call
      return unless should_run?
      return if cost.zero?

      wallet = @company.company_wallet
      return unless wallet

      deduct_from_wallet(amount: cost, description: description, action_type: action_type)
      @company.record_credit_usage!(cost)
      true
    end

    # The deduction core — shared by #call (live storage path) and
    # .deduct_amount (resource settlement). Returns false without a wallet.
    def deduct_from_wallet(amount:, description:, action_type:, source: nil, metadata: nil)
      wallet = @company.company_wallet
      return false unless wallet

      was_negative = false

      wallet.with_lock do
        was_negative = wallet.total_credit_balance.negative?

        remaining = deduct_plan(wallet, amount, description: description, action_type: action_type, metadata: metadata)
        if remaining.positive?
          remaining = deduct_from_balance(
            wallet, :promo, remaining, description: description, action_type: action_type, metadata: metadata
          )
        end
        if remaining.positive?
          wallet.deduct_from!(
            balance: :main, amount: remaining,
            source: source || @company, description: description, action_type: action_type, metadata: metadata
          )
        end
      end

      sync_status_past_an_expired_plan(wallet)

      if was_negative
        balance_after = wallet.total_credit_balance
        Rails.logger.warn(
          "[CompanyCreditDeduction] deduction while negative " \
          "company=#{@company.id} action=#{action_type} " \
          "balance_before=#{wallet.total_credit_balance + amount} cost=#{amount} balance_after=#{balance_after}"
        )
        @company.sync_credit_status!(total_credit_balance: balance_after)
      end
      true
    end

    private

    # -- Subclass contract -----------------------------------------------------

    # String key mirrored in RESOURCE_USAGE_RATES and CompanyUsageLog.action_type.
    def action_type
      raise NotImplementedError, "#{self.class} must implement #action_type"
    end

    # Human-readable description stored on wallet audit logs.
    def description
      action_type.to_s.tr("_", " ")
    end

    # Credit cost — resolved from RESOURCE_USAGE_RATES by default; subclasses
    # can override for place-specific pricing (storage overrides with its
    # computed per-scan cost).
    def cost
      RESOURCE_USAGE_RATES.fetch(action_type.to_sym, 0)
    end

    # Subclasses can guard the deduction (e.g. only when a feature is enabled).
    def should_run?
      @company.present?
    end

    # -- Deduction core helpers --------------------------------------------------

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
    def deduct_plan(wallet, amount, description:, action_type:, metadata: nil)
      return amount if amount.zero?

      subscription = @company.active_company_subscription
      return amount unless subscription&.live?

      taken = wallet.deduct_up_to!(
        balance: :subscription, amount: amount,
        source: subscription, description: description, action_type: action_type, metadata: metadata
      )
      amount - taken
    end

    # Drains as much as possible from one non-main balance; returns the
    # remaining amount. The wallet clamps the taken amount under its row lock.
    def deduct_from_balance(wallet, balance, amount, description:, action_type:, metadata: nil)
      return amount if amount.zero?

      taken = wallet.deduct_up_to!(
        balance: balance, amount: amount,
        source: @company, description: description, action_type: action_type, metadata: metadata
      )
      amount - taken
    end
  end
end
