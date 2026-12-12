# frozen_string_literal: true

# CancelAutoRenewalService — one responsibility: turn off auto-renewal on a
# company's active subscription plan. The current plan is untouched: it stays
# active until its expiration_date and its remaining plan credits stay usable
# until then (AutoBalanceService forfeits them at term end as usual). Already
# paid scheduled plans are not cancelled — they were bought outright and
# still start on their scheduled date. Renewal itself (charging and granting
# the next term) is not implemented yet; auto_renew is stored intent, not a
# charge (see docs/CREDIT_DEDUCTION.md).
module CompanySubscriptions
  class CancelAutoRenewalService
    Error = Class.new(StandardError)

    def initialize(company:)
      @company = company
    end

    def call
      @company.with_lock do
        subscription = @company.company_subscriptions.status_active.order(:starts_at).last
        raise Error, "No active subscription plan to cancel auto-renewal for" unless subscription

        subscription.update!(auto_renew: false) if subscription.auto_renew
        subscription
      end
    end
  end
end
