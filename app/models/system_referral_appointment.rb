# frozen_string_literal: true

# SystemReferralAppointment — Atomic purpose: the referrer<->referred edge
# of the system referral program, with both sides' credit snapshots.
#
# Why it exists: one redemption = one appointment. The amounts are
# snapshotted from the SYSTEM_REFERRAL_* constants at redemption so later
# constant changes never rewrite history; the row stays pending until the
# daily grant job credits both users' pools (SystemReferrals::GrantService)
# once the referred user has become a company owner.
# How it works: like CompanyCompanyAppointment this spans tenants, so it
# deliberately has NO company_id. One redemption per referred user ever
# (unique index). granted_at is the single grant stamp — both sides grant
# together in the same appointment transaction.
# Main associations: belongs_to :system_referral (referrer's code row),
# :referrer_user, :referred_user (both User).
class SystemReferralAppointment < ApplicationRecord
  # --- Attributes ---
  attribute :permission_resource_name, :string, default: -> { self.name }

  # --- Enums ---
  enum :lifecycle_status, LIFECYCLE_STATUS, prefix: true
  enum :workflow_status, WORKFLOW_STATUS, prefix: true

  # --- Associations ---
  belongs_to :system_referral
  belongs_to :referrer_user, class_name: "User"
  belongs_to :referred_user, class_name: "User"

  # --- Scopes ---
  scope :pending, -> { where(granted_at: nil) }

  # --- Validations ---
  validates :referred_user_id, uniqueness: true
  validates :referrer_credits, numericality: { only_integer: true, greater_than: 0 }
  validates :referred_credits, numericality: { only_integer: true, greater_than: 0 }
  validate :referrer_differs_from_referred

  # --- Methods ---
  def granted?
    granted_at.present?
  end

  private
    def referrer_differs_from_referred
      return if referrer_user_id.blank? || referred_user_id.blank?
      return if referrer_user_id != referred_user_id

      errors.add(:referred_user, "cannot be the same user as the referrer")
    end
end
