# frozen_string_literal: true

# Users::AccountErasureService — Atomic purpose: erase a normal user's
# Skyceer account (the User credential layer) without touching the company
# resources their User was weakly linked to.
#
# Why it exists: Skyceer manages Users; companies own Employee/Customer
# records. A normal user (company_employee, company_customer, or an unlinked
# self-signup) asking to delete their data gets exactly that split enforced:
# person records are unlinked (`user_id` nil) and stay with the company,
# while the credential layer (sessions, tokens, MFA, avatar/chat images,
# search/cache copies) is destroyed with the User. Consent rows and the
# erasure receipt survive as opaque-ID tombstones — proof without identity.
# Owners and Skyceer system/staff accounts are never eligible here: owners
# go through the developer-manual company offboarding path, and system/staff
# records are Skyceer-owned.
# How it works: eligibility is checked first (failures change nothing), then
# one transaction unlinks, scrubs credential-only links, writes the erasure
# receipt (DataSubjectRequest), and destroys the User. Global dependent:
# :destroy cascades on User stay untouched — safety comes from unlinking
# before destroy, never from bare user.destroy!.
# Main associations: User, Employee, Customer, CompanyOrder,
# CustomerUserAppointment, UserMfaMethod, CompanyTicketLog,
# DataSubjectRequest (receipt).
module Users
  class AccountErasureService
    # Messages are safe to show to the signed-in user in a toast.
    class Error < StandardError; end

    REASON_MESSAGES = {
      platform_staff: "Skyceer staff accounts cannot be deleted here.",
      system_account: "This is a Skyceer system account and cannot be deleted here.",
      company_owner: "Company owners cannot delete their account here. Please contact Skyceer support.",
      company_orders: "This account has company billing orders. Please contact Skyceer support.",
      child_users: "This account manages other logins. Please contact Skyceer support."
    }.freeze

    def self.call(...)
      new(...).call
    end

    def self.eligibility(user:)
      return { eligible: false, reason: :platform_staff } if user.platform_staff?
      return { eligible: false, reason: :system_account } if system_account?(user)
      return { eligible: false, reason: :company_owner } if user.companies.exists?
      return { eligible: false, reason: :company_orders } if CompanyOrder.where(user_id: user.id).exists?
      return { eligible: false, reason: :child_users } if user.child_users.exists?

      { eligible: true, reason: nil }
    end

    def self.system_account?(user)
      Employee.where(user_id: user.id, company_id: Company.system_companies).exists?
    end

    def initialize(user:)
      @user = user
    end

    def call
      eligibility = self.class.eligibility(user: @user)
      raise Error, REASON_MESSAGES.fetch(eligibility[:reason]) unless eligibility[:eligible]

      receipt = nil
      ActiveRecord::Base.transaction do
        company_ids = linked_company_ids

        unlink_person_records!
        scrub_credential_links!
        receipt = write_erasure_receipt!(company_ids)

        @user.destroy!
      end
      receipt
    end

    private

    def linked_company_ids
      employee_ids = Employee.where(user_id: @user.id).pluck(:company_id)
      customer_ids = Customer.where(user_id: @user.id).pluck(:company_id)
      (employee_ids + customer_ids).compact.uniq
    end

    # Person records keep existing under their company; only the weak
    # User link is cut. update! (not update_all) so cache/index hooks run.
    def unlink_person_records!
      Employee.where(user_id: @user.id).find_each do |employee|
        Rails.sync_cache.delete(CacheKeyService.employee_record(user_id: @user.id, company_id: employee.company_id))
        employee.update!(user: nil)
      end
      Customer.where(user_id: @user.id).find_each do |customer|
        customer.update!(user: nil)
      end
    end

    # Rows that exist only to connect this login to something: portal
    # appointments die with the login (the Customer stays), MFA methods are
    # the user's own credentials, ticket-log actors are scrubbed so the
    # audit timeline survives without the identity.
    def scrub_credential_links!
      CustomerUserAppointment.where(user_id: @user.id).destroy_all
      UserMfaMethod.where(user_id: @user.id).destroy_all
      CompanyTicketLog.where(actor_type: "User", actor_id: @user.id)
                      .update_all(actor_type: nil, actor_id: nil)
    end

    # The receipt stores IDs only — never name/email — so it proves
    # "user <id> in companies <ids> was erased at <time>" with no identity.
    def write_erasure_receipt!(linked_company_ids)
      now = Time.current
      DataSubjectRequest.create!(
        company_id: linked_company_ids.first,
        user_id: @user.id,
        request_type: :erasure,
        status: :completed,
        requested_at: now,
        completed_at: now,
        metadata: { "company_ids" => linked_company_ids }
      )
    end
  end
end
