# frozen_string_literal: true

# SystemReferrals::DailyGrantJob — daily scan of pending system referral
# appointments; grants both referral pools once the referred user has
# become a company owner (see SystemReferrals::GrantService). One row's
# failure never stops the scan — it retries on the next run. Partial index
# on granted_at IS NULL keeps the scan to pending rows only.
module SystemReferrals
  class DailyGrantJob < ApplicationJob
    queue_as :default

    def perform
      SystemReferralAppointment.pending.order(:created_at).find_each(batch_size: 100) do |appointment|
        GrantService.call(appointment: appointment)
      rescue StandardError => e
        Rails.logger.error("[SystemReferrals::DailyGrantJob] appointment #{appointment.id}: #{e.message}")
      end
    end
  end
end
