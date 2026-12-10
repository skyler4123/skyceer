# frozen_string_literal: true

# AutoBalanceService — one responsibility: move a company's plan bucket to the
# next term. It closes an expired active plan, forfeits its remaining plan
# credits, and activates the earliest due paid scheduled plan (or leaves the
# bucket at zero). One transition per run; the recurring job catches up on a
# backlog without granting several terms in one transaction.
#
# This is the only service allowed to call the wallet's plan write-off methods.
# It never calls CompanyCreditDeduction::* and never meters usage.
module CompanySubscriptions
  class AutoBalanceService
    def initialize(company:, now: Time.current)
      @company = company
      @now = now
    end

    # Returns true when it changed a plan or the wallet bucket.
    def call
      changed = false

      @company.with_lock do
        wallet = @company.company_wallet

        if wallet
          active = @company.company_subscriptions.status_active.order(:starts_at).first

          if active.present? && active.expiration_date.present? && active.expiration_date <= @now
            close_active!(active, wallet)
            changed = true
          elsif active.blank? || !active.live?
            due = next_due_plan
            if due
              activate!(due, wallet)
              changed = true
            end
          end
        end
      end

      changed
    end

    private

    def close_active!(active, wallet)
      due = next_due_plan

      # Expire the old row first so the one-active partial index allows the next
      # plan to become active. The wallet method returns the exact amount it
      # forfeited, so a concurrent deduction cannot make the audit amount stale.
      active.update!(status: :expired, expired_at: @now)

      forfeited =
        if due
          wallet.auto_balance_subscription!(
            next_amount: due.credit_amount,
            expired_source: active,
            activated_source: due,
            description: "Next plan activated"
          )
        else
          wallet.expire_subscription_credits!(source: active)
        end

      active.update!(credits_expired: forfeited)
      due&.update!(status: :active, activated_at: @now)
    end

    def activate!(plan, wallet)
      wallet.auto_balance_subscription!(
        next_amount: plan.credit_amount,
        expired_source: nil,
        activated_source: plan,
        description: "Plan activated"
      )
      plan.update!(status: :active, activated_at: @now)
    end

    def next_due_plan
      @company.company_subscriptions
        .status_scheduled
        .where("starts_at <= ?", @now)
        .order(:starts_at, :id)
        .first
    end
  end
end
