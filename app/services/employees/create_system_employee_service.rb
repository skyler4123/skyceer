# frozen_string_literal: true

# Employees::CreateSystemEmployeeService — Atomic purpose: give a platform
# staff user their system_employee record in the system company.
#
# Why it exists: every domain feature keys off Employee, including support
# ticket authorship. Platform staff are Users, not tenant employees, so staff
# replies need an Employee identity owned by the app itself: an Employee row
# in the system company (the same record shape tenant employees use, linked
# weakly to the staff User).
# How it works: find-or-create by (system company, user); category and
# property mapping are auto-assigned by Employee's concerns on create, same
# as the system company's owner employee. Only platform staff
# (admin/super_admin) may have a system_employee.
# Main associations: Employee, User, Company (system company).
module Employees
  class CreateSystemEmployeeService
    def self.call(...)
      new(...).call
    end

    def initialize(user:)
      @user = user
    end

    def call
      ensure_platform_staff!
      # System#ensure_company! heals a wiped system company (seed repair path).
      system_company = System.first&.ensure_company!
      raise Error, "System company is not provisioned." if system_company.blank?

      Employee.find_or_create_by!(company: system_company, user: @user) do |employee|
        # Email is the staff identity (User stores no name) and is unique
        # per company, unlike a shared "Support" label.
        employee.name = @user.email
        employee.email = @user.email
        employee.business_type = :full_time
      end
    end

    private

    def ensure_platform_staff!
      return if @user&.platform_staff?

      raise Error, "Only platform staff can have a system employee."
    end
  end
end
