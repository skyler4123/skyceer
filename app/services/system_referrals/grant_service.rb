# frozen_string_literal: true

# SystemReferrals::GrantService — the daily grant: when the referred user
# has become a company owner (system_role promoted on first company
# creation) with at least one kept company, credit BOTH users' referral
# pools in one transaction and stamp the appointment granted.
#
# Idempotent: the granted_at guard is rechecked inside the appointment row
# lock, and pool credits + stamp commit or roll back together. Returns
# true when this call granted, false when skipped (ineligible or already
# granted). Failures raise so the job can log and retry the row next run.
module SystemReferrals
  class GrantService
    def self.call(appointment:)
      new(appointment: appointment).call
    end

    def initialize(appointment:)
      @appointment = appointment
    end

    def call
      return false if @appointment.granted_at.present?
      return false unless eligible?

      granted = false
      @appointment.with_lock do
        next if @appointment.granted_at.present?

        referrer_pool = CodeService.ensure_for(@appointment.referrer_user)
        referred_pool = CodeService.ensure_for(@appointment.referred_user)

        # Lock pools in a stable order to avoid deadlocks between sides.
        [ referrer_pool, referred_pool ].sort_by(&:id).each(&:lock!)
        referrer_pool.credit_pool!(@appointment.referrer_credits)
        referred_pool.credit_pool!(@appointment.referred_credits)
        @appointment.update!(granted_at: Time.current)
        granted = true
      end
      granted
    end

    private
      def eligible?
        referred = @appointment.referred_user
        return false if referred.nil?

        referred.system_role_company_owner? && referred.companies.exists?
      end
  end
end
