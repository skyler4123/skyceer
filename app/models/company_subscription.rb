# frozen_string_literal: true

# CompanySubscription — Atomic purpose: one prepaid subscription credit plan
# sold by Skyceer to a company, with its grant, term, and queue position.
#
# Why it exists: a plan grants credits that expire at the end of a term, so the
# grant, the bonus rate, and the term must be snapshotted and auditable. Only a
# paid plan enters the queue; one plan is active at a time and later plans wait
# as `scheduled` until Auto Balance activates them.
# How it works: CompanySubscriptions::PurchaseService creates a pending record
# with its CompanyOrder; CompanyOrder#complete! calls
# CompanySubscriptions::PaymentService, which activates the plan immediately or
# schedules it after the current queue tail. CompanySubscriptions::AutoBalanceJob
# closes an expired active plan and activates the next due scheduled plan,
# replacing the wallet's subscription bucket with that plan's full grant.
# Main associations: belongs_to :company, :company_order, optional
# :renewed_from; has_many :company_wallet_logs as :source.
class CompanySubscription < ApplicationRecord
  # --- Attributes ---
  attribute :permission_resource_name, :string, default: -> { self.name }

  # --- Enums ---
  enum :country, COUNTRY_CODES, prefix: true, default: :us
  enum :currency, CURRENCIE_CODES, prefix: true, default: :usd
  enum :plan_code, COMPANY_SUBSCRIPTION_PLAN_CODES, prefix: true
  enum :status, {
    pending: 0,
    scheduled: 1,
    active: 2,
    expired: 3,
    cancelled: 4,
    failed: 5
  }, prefix: true, default: :pending
  enum :lifecycle_status, LIFECYCLE_STATUS, prefix: true, default: :active
  enum :workflow_status, WORKFLOW_STATUS, prefix: true, default: :pending
  enum :business_type, { system_to_business: 0 }, prefix: true, default: :system_to_business

  # --- Associations ---
  belongs_to :company
  belongs_to :company_order
  belongs_to :renewed_from, class_name: "CompanySubscription", optional: true
  has_one :company_invoice, through: :company_order
  has_one :renewal, class_name: "CompanySubscription", foreign_key: :renewed_from_id,
    inverse_of: :renewed_from, dependent: :nullify
  has_many :company_wallet_logs, as: :source, dependent: :nullify

  # --- Scopes ---
  scope :live, -> { status_active.where("expiration_date > ?", Time.current) }
  scope :queued, -> { where(status: [ :active, :scheduled ]).order(:expiration_date) }
  scope :due, ->(time = Time.current) { status_scheduled.where("starts_at <= ?", time).order(:starts_at) }

  # --- Validations ---
  validates :duration_days, :base_money_amount_cents, :money_amount_cents,
    :base_credit_amount, :credit_amount,
    presence: true, numericality: { only_integer: true, greater_than: 0 }
  validates :discount_basis_points, presence: true,
    numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validates :starts_at, :expiration_date, presence: true
  validates :plan_code, :country, :currency, presence: true
  validates :company_order_id, uniqueness: true
  validate :expiration_must_follow_start
  validate :plan_must_be_configured
  validate :credit_amount_must_match_bonus
  validate :only_one_active_per_company, if: :status_active?

  # --- Methods ---

  # +20% credits by default: (500_000 * 12_000) / 10_000 = 600_000.
  def self.granted_credit_amount(base_credit_amount, discount_basis_points = COMPANY_SUBSCRIPTION_BONUS_BASIS_POINTS)
    base = base_credit_amount.to_i
    return 0 unless base.positive?

    (base * (10_000 + discount_basis_points.to_i)) / 10_000
  end

  def self.plan_definition(country:, plan_code:)
    return if country.blank? || plan_code.blank?

    COMPANY_SUBSCRIPTION_PLANS.dig(country.to_sym, plan_code.to_sym)
  end

  # Usable plan credits: the plan must be active and its term must not have ended.
  def live?
    status_active? && expiration_date.present? && expiration_date > Time.current
  end

  private

  def expiration_must_follow_start
    return if starts_at.blank? || expiration_date.blank?
    return if expiration_date > starts_at

    errors.add(:expiration_date, "must be after the start")
  end

  def plan_must_be_configured
    plan = self.class.plan_definition(country: country, plan_code: plan_code)
    if plan.blank?
      errors.add(:plan_code, "is not configured for this country")
      return
    end

    errors.add(:duration_days, "does not match the plan") if duration_days != plan[:duration_days]
    errors.add(:base_money_amount_cents, "does not match the plan") if base_money_amount_cents != plan[:base_money_amount_cents]
    errors.add(:base_credit_amount, "does not match the plan") if base_credit_amount != plan[:base_credit_amount]
    errors.add(:money_amount_cents, "must equal the plan price") if money_amount_cents != plan[:base_money_amount_cents]
    errors.add(:discount_basis_points, "does not match the plan") if discount_basis_points != plan[:discount_basis_points]
  end

  def credit_amount_must_match_bonus
    expected = self.class.granted_credit_amount(base_credit_amount, discount_basis_points)
    return if credit_amount == expected

    errors.add(:credit_amount, "does not match the plan bonus (#{expected} credits expected)")
  end

  def only_one_active_per_company
    return if company_id.blank?

    scope = self.class.status_active.where(company_id: company_id)
    scope = scope.where.not(id: id) if persisted?
    return unless scope.exists?

    errors.add(:status, "already has an active plan for this company")
  end
end
