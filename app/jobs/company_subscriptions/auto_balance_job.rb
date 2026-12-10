# frozen_string_literal: true

# AutoBalanceJob — periodic sweep for plan boundaries. It finds companies with
# an expired active plan or a due scheduled plan and lets AutoBalanceService do
# the single transition. One bad company must not block the rest; the next run
# retries it.
module CompanySubscriptions
  class AutoBalanceJob < ApplicationJob
    queue_as :default

    def perform(now = Time.current)
      company_ids = CompanySubscription
        .where(status: [ :active, :scheduled ])
        .where(
          "(status = ? AND expiration_date <= ?) OR (status = ? AND starts_at <= ?)",
          CompanySubscription.statuses[:active], now,
          CompanySubscription.statuses[:scheduled], now
        )
        .distinct
        .pluck(:company_id)

      Company.where(id: company_ids).find_each do |company|
        begin
          AutoBalanceService.new(company: company, now: now).call
        rescue StandardError => e
          Rails.logger.error(
            "[CompanySubscriptions::AutoBalanceJob] company=#{company.id} #{e.class}: #{e.message}"
          )
        end
      end
    end
  end
end
