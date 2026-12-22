# frozen_string_literal: true

# SystemReferralAllocation — Atomic purpose: append-only ledger row for one
# movement of referral pool credits into a company wallet.
#
# Why it exists: allocations are money movements that must stay explainable
# after the fact — who allocated, to which of their companies, how much,
# when. The destination CompanyWalletLog points back here via its
# polymorphic source; this row is the pool-side half of that audit pair.
# How it works: created only by SystemReferrals::AllocateService inside the
# same transaction that debits the pool and credits the company wallet
# promo balance. The company must belong to the referral's user — enforced
# here as a model validation and again in the service.
# Main associations: belongs_to :system_referral, :company.
class SystemReferralAllocation < ApplicationRecord
  # --- Attributes ---
  attribute :permission_resource_name, :string, default: -> { self.name }

  # --- Enums ---
  enum :lifecycle_status, LIFECYCLE_STATUS, prefix: true
  enum :workflow_status, WORKFLOW_STATUS, prefix: true

  # --- Associations ---
  belongs_to :system_referral
  belongs_to :company

  # --- Validations ---
  validates :credits, numericality: { only_integer: true, greater_than: 0 }
  validate :company_belongs_to_referral_user

  private
    def company_belongs_to_referral_user
      return if system_referral.blank? || company.blank?
      return if company.user_id == system_referral.user_id

      errors.add(:company, "must belong to the referral user")
    end
end
