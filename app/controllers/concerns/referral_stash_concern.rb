# frozen_string_literal: true

# ReferralStashConcern — consumes the system-referral stash cookie set by
# RegistrationsController#new when a visitor arrived via /sign_up?ref=CODE.
# The cookie is always cleared; redemption happens only for brand-new
# accounts (returning users keep their late paste-box option instead).
# Failures are logged and swallowed — a referral must never block sign-in.
module ReferralStashConcern
  extend ActiveSupport::Concern

  private
    def consume_system_referral_stash!(user, newly_created:)
      code = cookies.delete(SYSTEM_REFERRAL_STASH_COOKIE)
      return if code.blank? || !newly_created

      result = SystemReferrals::RedeemService.call(code: code, referred_user: user)
      Rails.logger.warn("[SystemReferrals] stash redeem failed: #{result[:errors]&.join(', ')}") unless result[:success]
    rescue StandardError => e
      Rails.logger.warn("[SystemReferrals] stash redeem failed: #{e.message}")
    end
end
