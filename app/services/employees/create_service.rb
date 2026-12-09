# frozen_string_literal: true

# Employees::CreateService — Atomic purpose: create an employee together with
# the owner-only extras that must be all-or-nothing: a role assignment and an
# optional login.
#
# Why it exists: creating a login can fail after the employee row is built
# (duplicate email, wrong owner), and that must not leave a half-onboarded
# employee behind. The owner-only fields also need one enforcement point rather
# than being re-checked in the controller.
# How it works: validates owner-only inputs, then creates employee, optional
# EmployeeRoleAppointment, and optional User link in one transaction.
# CreateLoginService schedules the invitation email after commit.
# Main associations: Company, Employee, Role, Employees::CreateLoginService.
module Employees
  class CreateService
    def self.call(...)
      new(...).call
    end

    def initialize(company:, attributes:, actor_employee:, role_id: nil, create_login: false)
      @company = company
      @attributes = attributes
      @actor_employee = actor_employee
      @role_id = role_id
      @create_login = ActiveModel::Type::Boolean.new.cast(create_login)
    end

    def call
      ensure_owner_for_privileged_fields!

      employee = nil
      login_user = nil
      ActiveRecord::Base.transaction do
        employee = @company.employees.create!(@attributes)
        assign_role!(employee)
        if @create_login
          login_user = Employees::CreateLoginService.new(
            employee: employee,
            actor_employee: @actor_employee
          ).call(send_invitation: false)
        end
      end

      if login_user
        UserMailer.with(user: login_user, company: @company).invitation_instructions.deliver_later
      end

      employee
    end

    private

    def ensure_owner_for_privileged_fields!
      return if @role_id.blank? && !@create_login
      return if @actor_employee&.owner_role?

      raise Error, "Only the company owner can create logins or assign roles."
    end

    def assign_role!(employee)
      return if @role_id.blank?

      role = @company.roles.where.not(name: OWNER_BUSINESS_TYPE).find_by(id: @role_id)
      raise Error, "Selected role is not available." if role.nil?

      EmployeeRoleAppointment.create!(
        employee: employee,
        role: role
      )
    end
  end
end
