# frozen_string_literal: true

# PaymentService — one responsibility: turn a paid pending subscription into an
# active plan or a scheduled one. It is called by CompanyOrder#complete! inside
# the credit-purchase chain.
#
# - No live plan: the plan starts now and its grant replaces the wallet bucket.
# - A live active/scheduled tail: the plan waits at the tail's expiration.
# - An expired active is closed first, so the one-active partial index holds and
#   the old plan's unused credits are forfeited before the new grant.
#
# No credits are added for a scheduled plan; AutoBalance activates it later.
module CompanySubscriptions
  class PaymentService
    Error = Class.new(StandardError)

    def initialize(subscription:, now: Time.current)
      @subscription = subscription
      @company = subscription.company
      @now = now
    end

    def call
      @company.with_lock do
        @subscription.reload

        if @subscription.status_active? || @subscription.status_scheduled?
          next
        end
        unless @subscription.status_pending?
          raise Error, "Subscription is not awaiting payment"
        end
        raise Error, "Company wallet is missing" unless @company.company_wallet

        AutoBalanceService.new(company: @company, now: @now).call if expired_active_exists?

        tail = QueueService.new(company: @company, now: @now).tail

        if tail
          @subscription.update!(
            status: :scheduled,
            starts_at: tail.expiration_date,
            expiration_date: tail.expiration_date + @subscription.duration_days.days,
            renewed_from: tail
          )
        else
          @subscription.update!(
            status: :active,
            starts_at: @now,
            expiration_date: @now + @subscription.duration_days.days,
            activated_at: @now,
            renewed_from: nil
          )
          @company.company_wallet.auto_balance_subscription!(
            next_amount: @subscription.credit_amount,
            expired_source: nil,
            activated_source: @subscription,
            description: "Plan activated"
          )
        end
      end

      @subscription
    end

    private

    def expired_active_exists?
      @company.company_subscriptions
        .status_active
        .where("expiration_date <= ?", @now)
        .exists?
    end
  end
end
