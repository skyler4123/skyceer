# frozen_string_literal: true

# SystemReferrals::RedeemService — records one redemption of a system
# referral code as a PENDING appointment. No credits move here: the daily
# grant job (SystemReferrals::GrantService) credits both pools once the
# referred user has become a company owner.
#
# Returns { success: true, appointment: } | { success: false, errors: [...] }.
module SystemReferrals
  class RedeemService
    def self.call(code:, referred_user:)
      new(code: code, referred_user: referred_user).call
    end

    def initialize(code:, referred_user:)
      @code = code.to_s.strip.upcase
      @referred_user = referred_user
    end

    def call
      return failure("Enter a referral code.") if @code.blank?

      referral = SystemReferral.find_by(code: @code)
      return failure("This referral code is not valid.") if referral.nil?
      return failure("You cannot use your own referral code.") if referral.user_id == @referred_user.id
      return failure("You have already used a referral code.") if SystemReferralAppointment.exists?(referred_user: @referred_user)

      appointment = SystemReferralAppointment.create!(
        system_referral: referral,
        referrer_user: referral.user,
        referred_user: @referred_user,
        referrer_credits: SYSTEM_REFERRAL_REFERRER_CREDITS,
        referred_credits: SYSTEM_REFERRAL_REFERRED_CREDITS
      )
      { success: true, appointment: appointment }
    rescue ActiveRecord::RecordInvalid => e
      failure(*e.record.errors.full_messages)
    rescue ActiveRecord::RecordNotUnique
      failure("You have already used a referral code.")
    end

    private
      def failure(*errors)
        { success: false, errors: errors.flatten }
      end
  end
end
