# frozen_string_literal: true

# PaymentMethod — Atomic purpose: global gateway/payment catalog entry (QR,
# redirect, cash, wallet) defined by the platform.
#
# Why it exists: one definition per gateway strategy, shared by every tenant;
# company/branch scoping and merchant credentials live on the appointment rows,
# not here (see docs/PAYMENT_METHODS.md).
# How it works: has_many company/branch payment method appointments and
# transactions (nullify). system_payment? covers cash, wallet auto-debit and
# external QR strategies; strategy is required for external gateways. implemented_strategy?
# reports whether the running environment can process the strategy (system
# payment or a class registered in GATEWAY_STRATEGY_CLASSES); production hides
# the mock strategies, so their rows are skipped when company appointments seed.
# Main associations: has_many :company_payment_method_appointments,
# :branch_payment_method_appointments (dependent: :destroy); has_many :companies,
# :branches through them; has_many :transactions (dependent: :nullify).
class PaymentMethod < ApplicationRecord
  # --- Specific Real-World Lifecycle Map ---
  LIFECYCLE_STATUSES = {
    draft: 0,       # Initial creation phase; missing gateway parameters or branch assignment
    active: 1,      # Live and available at POS / Checkout interfaces
    maintenance: 2, # Temporarily unavailable (e.g., provider gateway maintenance)
    disabled: 3,    # Toggled off by store admin; hidden from POS / Checkout selections
    deprecated: 4,  # Phased out; visible only for pending refunds/reconciliations
    archived: 5     # Soft-deleted/retired; retained solely for financial record compliance
  }.freeze

  # Strategies that start active at company creation: cash needs no gateway
  # call and mock gateways need no merchant credentials. External gateways
  # start inactive until the owner configures their merchant identity.
  AUTO_ACTIVE_STRATEGIES = %i[cash mock_qr_gateway mock_redirect_gateway].freeze

  attribute :permission_resource_name, :string, default: -> { self.name }

  enum :country, COUNTRY_CODES, prefix: true, default: :us
  enum :timezone, TIMEZONES, prefix: true, default: :utc
  enum :currency, CURRENCIE_CODES, prefix: true, default: :usd

  # --- Enums ---
  enum :lifecycle_status, LIFECYCLE_STATUSES, prefix: true, default: :draft
  enum :workflow_status, WORKFLOW_STATUS, prefix: true
  enum :business_type, {
    b2c: 0,
    b2b: 1
  }
  enum :payment_mode, {
    qr: 0,           # Frontend: Render dynamic/static QR code
    redirect: 1,     # Frontend: Redirect window to hosted provider page
    cash: 2,         # Frontend: Display manual drawer / receipt instructions
    external_qr: 3   # Frontend: Confirm-only — customer pays the store's printed QR outside the app
  }
  enum :strategy, GATEWAY_STRATEGIES, prefix: true
  # --- Associations ---
  has_many :company_payment_method_appointments, dependent: :destroy
  has_many :companies, through: :company_payment_method_appointments
  has_many :branch_payment_method_appointments, dependent: :destroy
  has_many :branches, through: :branch_payment_method_appointments

  has_many :transactions, dependent: :nullify

  # --- Validations ---
  validates :name, presence: true, uniqueness: true, length: { maximum: 255 }
  validates :code, presence: true, uniqueness: true
  validates :business_type, presence: true
  validates :payment_mode, presence: true
  validates :strategy, presence: true, unless: :system_payment?

  def implemented_strategy?
    return true if system_payment?

    key = strategy&.to_sym
    return false unless key

    GATEWAY_STRATEGIES.key?(key) && GATEWAY_STRATEGY_CLASSES.key?(key)
  end

  def auto_active_strategy?
    strategy.present? && AUTO_ACTIVE_STRATEGIES.include?(strategy.to_sym)
  end

  def cash_payment?
    strategy_cash?
  end

  def external_qr_payment?
    strategy_external_qr?
  end

  def system_payment?
    strategy_cash? || strategy_wallet_auto_debit? || strategy_external_qr?
  end
end
