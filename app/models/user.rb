# frozen_string_literal: true

# User — Atomic purpose: authenticated account identity (owner, staff, customer,
# or super admin) that owns sessions and, for owners, their companies.
#
# Why it exists: one login identity can own multiple companies (owner) or be
# linked to employee/customer records; system_role selects the portal and
# permission scope (see docs/AUTHENTICATION.md, docs/ABAC.md).
# How it works: has_secure_password plus generated email-verification and
# password-reset tokens; sign-in sessions are separate Session rows. Password
# changes delete the user's other sessions, and cache hooks keep the user cache
# fresh. #company_owner resolves the parent/owner user. The User stores no
# profile data (name/phone/photo belong to the linked Employee record); #avatar
# delegates to the first kept employee — see docs/PERSONAL_DATA_PROTECTION.md.
# Main associations: has_many :sessions, :sign_in_tokens, :companies, :employees,
# :customers, :child_users (dependent: :destroy); belongs_to :parent_user
# (optional); has_many :assigned_company_tickets (nullify).
class User < ApplicationRecord
  # --- Concerns ---
  include User::CacheConcern
  include AddressConcern
  include User::OmniauthConcern
  include User::RetailConcern
  include User::SearchConcern

  EMAIL_VERIFICATION_TOKEN_EXPIRY = 2.days

  # `name` here is Class#name ("User"): the attribute default proc runs in
  # class context, and ABAC wants the resource type, not a person's name.
  attribute :permission_resource_name, :string, default: -> { name }
  attribute :verified, :boolean, default: false

  normalizes :email, with: -> { _1.strip.downcase }
  # Personas are grouped by system_role; the mobile sign-in branch reads this:
  #   staff portal    → :super_admin, :admin
  #   employee portal → :company_owner, :company_employee, :company_customer
  enum :system_role, {
    super_admin: 0,
    admin: 1,
    company_owner: 2,
    company_employee: 3,
    company_customer: 4
  }, prefix: true
  has_secure_password

  generates_token_for :email_verification, expires_in: EMAIL_VERIFICATION_TOKEN_EXPIRY do
    email
  end

  generates_token_for :password_reset, expires_in: PASSWORD_RESET_TOKEN_EXPIRY do
    password_salt.last(10)
  end

  has_many :sessions, dependent: :destroy
  # Consent rows are proof: they survive account erasure as opaque-ID
  # tombstones (user_id kept, FK dropped), so no dependent option here.
  has_many :consent_records
  has_many :sign_in_tokens, dependent: :destroy
  # Scheduled account purges survive the user as opaque tombstones (no FK);
  # the completed row is operational audit, not a cascade target.
  has_many :purge_users

  has_many :companies, dependent: :destroy
  has_many :employees, dependent: :destroy
  has_many :customers, dependent: :destroy
  belongs_to :parent_user, class_name: "User", optional: true
  has_many :child_users, class_name: "User", foreign_key: "parent_user_id", dependent: :destroy
  has_many :assigned_company_tickets, class_name: "CompanyTicket",
           foreign_key: :assigned_user_id, dependent: :nullify
  # System referral (owner-to-owner, above tenancy): one code/pool row and
  # the appointments on either side. Destroyed with the user so account
  # erasure leaves no referral linkage behind; already-allocated credits
  # stay in company wallets (see Users::AccountErasureService).
  has_one :system_referral, dependent: :destroy
  has_many :system_referral_appointments_as_referrer, class_name: "SystemReferralAppointment",
           foreign_key: :referrer_user_id, dependent: :destroy, inverse_of: :referrer_user
  has_many :system_referral_appointments_as_referred, class_name: "SystemReferralAppointment",
           foreign_key: :referred_user_id, dependent: :destroy, inverse_of: :referred_user
  validates :email, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :password, allow_nil: true, length: { minimum: 12 }
  validate :staff_email_must_be_allowlisted
  validate :staff_listed_email_must_use_matching_role, on: :create

  after_commit :refresh_cache, on: [ :create, :update ]
  after_commit :remove_cache, on: :destroy
  before_validation if: :email_changed?, on: :update do
    self.verified = false
  end

  after_update if: :password_digest_previously_changed? do
    sessions.where.not(id: Current.session_id).delete_all
  end

  # --- Business Logic Associations ---

  # --- Custom Methods ---
  # Alias for `parent_user` to provide a more descriptive name for the owner of a branch.
  def company_owner
    return self if parent_user.nil?
    parent_user
  end

  # Alias for `child_users` to represent users who are employees under this user.
  def employee_users
    child_users
  end

  # The employee record that owns this account's avatar photo: the first kept
  # employee (earliest created). Discarded employees never count. Nil when the
  # user has no employee record (fresh sign-up, customer, unprovisioned staff).
  def avatar_employee
    employees.kept.order(:created_at, :id).first
  end

  # Avatar URL of #avatar_employee's attachment (profile variant by default),
  # or "" when there is no employee / no photo so the UI renders its fallback.
  def avatar_url(variant = :profile)
    employee = avatar_employee
    return "" if employee.nil? || !employee.avatar_attachment.attached?

    employee.avatar_url(variant)
  end

  # Delegating reader used by payloads/layouts that historically read the
  # `users.avatar` column: first employee's avatar URL, or nil.
  def avatar
    avatar_url(:profile).presence
  end

  def accessible_companies
    case system_role&.to_sym
    when :super_admin
      platform_super_admin? ? Company.all : []
    when :admin
      platform_staff? ? Company.all : []
    when :company_owner
      companies # Uses the association directly
    when :company_employee
      # Use &. to avoid errors if an employee record is missing
      [ employees&.map(&:company) ].flatten.compact
    when :company_customer
      # Customers might see companies they have orders with
      [ customers&.map(&:company) ].flatten.compact
    else
      []
    end
  end

  # Platform staff: admin portal, ticket assignment, and cross-company access.
  # Staff requires BOTH the DB role and the email allowlist entry
  # (SYSTEM_SUPER_ADMIN_EMAILS / SYSTEM_ADMIN_EMAILS); the lists never cross.
  def platform_staff?
    platform_super_admin? || (system_role_admin? && SYSTEM_ADMIN_EMAILS.include?(email))
  end

  def platform_super_admin?
    system_role_super_admin? && SYSTEM_SUPER_ADMIN_EMAILS.include?(email)
  end

  # The pending/processing PurgeUser locking this account out, if any.
  def pending_purge_user
    purge_users.active.order(created_at: :desc).first
  end

  def scheduled_for_deletion?
    pending_purge_user.present?
  end

  # Version aggregate for the mobile company switcher cache. The employee count
  # catches membership removals (which do not change the remaining max
  # updated_at); the two maxima catch membership additions/updates and company
  # renames.
  def mobile_companies_cache_version
    stats = employees.joins(:company).select(
      "COUNT(*) AS employee_count",
      "MAX(employees.updated_at) AS employee_max_updated_at",
      "MAX(companies.updated_at) AS company_max_updated_at"
    ).take

    [
      stats.employee_count.to_i,
      stats.employee_max_updated_at&.to_f,
      stats.company_max_updated_at&.to_f
    ].join(":")
  end

  def permissions
    case system_role&.to_sym
    when :super_admin
      platform_super_admin? ? :all : {}
    when :admin
      platform_staff? ? :all : {}
    when :company_owner
      :all # Uses the association directly
    when :company_employee
      employee.permissions
    when :company_customer
      # Customers might see companies they have orders with
      {}
    else
      {}
    end
  end

  # New Company is a master-account (owner) flow: company owners can add
  # companies up to MAX_COMPANIES_PER_OWNER, and accounts that do not belong
  # to any company yet create their first one (fresh signups — including
  # Google, which start as :company_employee). Platform admins use the admin
  # dashboard, and members of existing companies (company_employee /
  # company_customer) must not — company creation promotes the creator to
  # :company_owner (Company#initialize_company). First companies are capped
  # globally by MAX_COMPANY_OWNERS; the per-owner cap applies on top for
  # existing owners.
  def can_create_company?
    company_creation_block_reason.nil?
  end

  # nil when the account may create a company right now; otherwise why:
  #   :platform_staff   — admins create companies from the admin portal instead
  #   :company_limit    — owner already has MAX_COMPANIES_PER_OWNER companies
  #   :existing_company — already belongs to a company without being its owner
  #   :owner_limit      — first-company creation is temporarily closed
  def company_creation_block_reason
    return :platform_staff if platform_staff?

    if system_role_company_owner?
      # companies.count keeps the default (kept) scope and counts every
      # workflow_status — suspended and disabled companies still count
      # toward the cap.
      return :company_limit if companies.count >= MAX_COMPANIES_PER_OWNER

      return nil
    end

    return :existing_company unless accessible_companies.empty?
    return :owner_limit if self.class.where(system_role: :company_owner).count >= MAX_COMPANY_OWNERS

    nil
  end
  # ----------------------------------------------------------------------------------------------------

  private

  # A staff role is only creatable/updatable with an email on the matching
  # allowlist (see constants.rb). Non-staff roles are unaffected.
  def staff_email_must_be_allowlisted
    return unless system_role_super_admin? || system_role_admin?
    return if platform_staff?

    errors.add(:email, "is not authorized for platform staff access")
  end

  # Listed staff emails are sign-in only: public sign-up, Google account
  # creation, and other create paths may not claim them for a non-staff role.
  # Staff rows are created by boot provisioning (Seed::Global::StaffService).
  # Create-only, so a pre-existing non-staff account that holds a listed email
  # stays updatable until its conflict is resolved manually.
  def staff_listed_email_must_use_matching_role
    return if system_role_super_admin? || system_role_admin?
    return unless SYSTEM_SUPER_ADMIN_EMAILS.include?(email) || SYSTEM_ADMIN_EMAILS.include?(email)

    errors.add(:email, "is reserved for platform staff sign-in")
  end

  def refresh_cache
    attrs = attributes
    self.class.defined_enums.each do |enum_name, mapping|
      value = attrs[enum_name]
      attrs[enum_name] = mapping[value] if value.is_a?(String) && mapping.key?(value)
    end
    Rails.sync_cache.write(
      CacheKeyService.user(id),
      attrs,
      expires_in: CACHE_DEFAULT_EXPIRY
    )
  end

  def remove_cache
    Rails.sync_cache.delete(CacheKeyService.user(id))
  end
end
