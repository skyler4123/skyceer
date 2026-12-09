# frozen_string_literal: true

# Employees::CreateLoginService — Atomic purpose: give an employee a login
# identity without ever exposing a usable password.
#
# Why it exists: an owner may create an employee with no login, or add one
# later. The account needs a password because users.password_digest is NOT NULL,
# but nobody may know it; the employee sets their own through a 15-minute reset
# link. See docs/AUTHENTICATION.md §8.
# How it works: enforces owner-only provisioning, normalizes the email, reuses
# an existing User only when it belongs to the same owner (the owner's other
# companies), otherwise creates a User with a random password, links
# employee.user, and enqueues the invitation after its own transaction. Callers
# that wrap this in a larger transaction pass send_invitation: false and send
# after their commit. One User has one owner; cross-owner sharing is not
# supported.
# Main associations: Employee, User (parent_user = company.user), UserMailer.
module Employees
  class CreateLoginService
    def self.call(...)
      new(...).call
    end

    def initialize(employee:, actor_employee:, email: nil)
      @employee = employee
      @actor_employee = actor_employee
      @email = email
    end

    def call(send_invitation: true)
      ensure_owner!
      ensure_employee_belongs_to_actor_company!
      raise Error, "This employee already has a login." if @employee.user_id.present?

      email = normalized_email
      raise Error, "Email is required to create a login." if email.blank?

      user = nil
      ActiveRecord::Base.transaction do
        user = find_or_create_user!(email)
        @employee.update!(user: user)
      end

      enqueue_invitation(user) if send_invitation
      user
    end

    private

    def ensure_owner!
      return if @actor_employee&.owner_role?

      raise Error, "Only the company owner can create logins."
    end

    def ensure_employee_belongs_to_actor_company!
      return if @actor_employee && @employee.company_id == @actor_employee.company_id

      raise Error, "This employee does not belong to your company."
    end

    def normalized_email
      raw = @email.nil? ? @employee.email : @email
      raw.to_s.strip.downcase
    end

    def find_or_create_user!(email)
      existing = User.find_by(email: email)
      return create_user!(email) if existing.nil?

      # A User has exactly one owner. An account with no owner is a self-signup
      # account and must not be claimed by an owner through employee provisioning.
      if existing.parent_user_id.nil?
        raise Error, "This email already has an account that is not managed by this owner. Use a different email."
      end

      unless existing.parent_user_id == @employee.company.user_id
        raise Error, "This email already belongs to another owner's account. Use a different email."
      end

      unless existing.system_role_company_employee?
        raise Error, "This email belongs to an account that cannot be used as an employee login."
      end

      if existing.employees.where(company_id: @employee.company_id).where.not(id: @employee.id).exists?
        raise Error, "This user is already linked to another employee in this company."
      end

      existing
    end

    def create_user!(email)
      password = SecureRandom.base58(INVITED_USER_PASSWORD_LENGTH)
      first_name, last_name = @employee.name.to_s.strip.split(/\s+/, 2)

      User.create!(
        email: email,
        password: password,
        password_confirmation: password,
        system_role: :company_employee,
        verified: true,
        parent_user: @employee.company.user,
        first_name: first_name,
        last_name: last_name
      )
    rescue ActiveRecord::RecordNotUnique
      raise Error, "This email already has an account. Please try again."
    end

    def enqueue_invitation(user)
      UserMailer.with(user: user, company: @employee.company).invitation_instructions.deliver_later
    end
  end
end
