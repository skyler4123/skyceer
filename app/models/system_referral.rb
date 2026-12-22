# frozen_string_literal: true

# SystemReferral — Atomic purpose: one user's immutable share code plus
# their referral credit pool (platform-level, above tenancy).
#
# Why it exists: the system referral program links owner users across
# companies; the code belongs to the user while the earned promo credits
# wait in this pool until the owner allocates them into their own company
# wallets. No company_id by design — like CompanyCompanyAppointment this
# spans tenants (the future company-scoped program will be CompanyReferral).
# How it works: created lazily by SystemReferrals::CodeService; the code is
# generated once (`REF-XXXXXXXX`) and never changes (no update endpoint).
# Pool balances are numbers only: the daily grant job credits them
# (SystemReferrals::GrantService) and allocations debit them
# (SystemReferrals::AllocateService), always under row lock.
# Main associations: belongs_to :user; has_many :system_referral_appointments,
# :system_referral_allocations (dependent: :destroy).
class SystemReferral < ApplicationRecord
  # --- Attributes ---
  attribute :permission_resource_name, :string, default: -> { self.name }
  normalizes :code, with: -> { _1&.strip&.upcase }

  # --- Enums ---
  enum :lifecycle_status, LIFECYCLE_STATUS, prefix: true
  enum :workflow_status, WORKFLOW_STATUS, prefix: true

  # --- Associations ---
  belongs_to :user
  has_many :system_referral_appointments, dependent: :destroy
  has_many :system_referral_allocations, dependent: :destroy

  # --- Validations ---
  validates :user_id, uniqueness: true
  validates :code, presence: true, uniqueness: true,
            format: { with: /\A[A-Z0-9][A-Z0-9-]*\z/ }
  validates :available_credits, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validates :earned_credits, numericality: { only_integer: true, greater_than_or_equal_to: 0 }

  # --- Callbacks ---
  before_validation :generate_code, on: :create

  # --- Methods ---

  # Credits the pool (daily grant job path). Callers hold the row lock via
  # with_lock and own the surrounding transaction.
  def credit_pool!(amount)
    raise ArgumentError, "amount must be a positive integer" unless amount.is_a?(Integer) && amount.positive?

    update_columns(
      available_credits: available_credits + amount,
      earned_credits: earned_credits + amount
    )
  end

  # Debits the pool (allocation path). Callers hold the row lock via
  # with_lock and own the surrounding transaction.
  def debit_pool!(amount)
    raise ArgumentError, "amount must be a positive integer" unless amount.is_a?(Integer) && amount.positive?
    raise ArgumentError, "insufficient referral credits" if amount > available_credits

    update_columns(available_credits: available_credits - amount)
  end

  private
    def generate_code
      return if code.present?

      self.code = "#{SYSTEM_REFERRAL_CODE_PREFIX}-#{SecureRandom.alphanumeric(SYSTEM_REFERRAL_CODE_LENGTH).upcase}"
    end
end
