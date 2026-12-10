# frozen_string_literal: true

# QueueService — one responsibility: find the tail of a company's paid plan
# queue. Only active and scheduled plans are queued; a pending (unpaid) plan is
# never a scheduling anchor, and an expired active plan is excluded until Auto
# Balance closes it.
module CompanySubscriptions
  class QueueService
    def initialize(company:, now: Time.current)
      @company = company
      @now = now
    end

    # Latest live active or scheduled plan; nil when the queue is empty.
    def tail
      @company.company_subscriptions
        .where(status: [ :active, :scheduled ])
        .where("expiration_date > ?", @now)
        .order(:expiration_date, :id)
        .last
    end

    # A new paid plan starts when the current queue tail ends (or now when the
    # queue is empty).
    def next_start_at
      tail&.expiration_date || @now
    end
  end
end
