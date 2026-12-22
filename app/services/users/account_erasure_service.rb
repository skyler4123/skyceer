# frozen_string_literal: true

# Users::AccountErasureService — Atomic purpose: schedule, restore, and finally
# erase a normal user's account (the User credential layer) without
# touching the company resources their User was weakly linked to.
#
# Why it exists: the app manages Users; companies own Employee/Customer
# records. A normal user (company_employee, company_customer, or an unlinked
# self-signup) asking to delete their account first gets a 30-day undo window
# (schedule → locked out, restore link emailed) and only then the hard erase.
# Person records are unlinked (`user_id` nil) at purge time and stay with the
# company, while the credential layer (sessions, tokens, MFA, chat images,
# search/cache copies) is destroyed with the User. The User stores no avatar
# of its own — the photo lives on the Employee record and stays with the
# company. Consent rows and
# the erasure receipt survive as opaque-ID tombstones — proof without identity.
# Owners and the app system/staff accounts are never eligible here: owners
# go through the developer-manual company offboarding path, and system/staff
# records are the app-owned.
# How it works: schedule creates a PurgeUser row and destroys every session in
# one transaction (nothing irreversible yet, so restore is just cancelling the
# row); purge re-checks eligibility, then one transaction unlinks, scrubs
# credential-only links, writes the erasure receipt (DataSubjectRequest),
# completes the PurgeUser row, and destroys the User. Global dependent:
# :destroy cascades on User stay untouched — safety comes from unlinking
# before destroy, never from bare user.destroy!.
# Main associations: User, PurgeUser, Employee, Customer, CompanyOrder,
# CustomerUserAppointment, UserMfaMethod, CompanyTicketLog,
# DataSubjectRequest (receipt).
module Users
  class AccountErasureService
    # Messages are safe to show to the signed-in user in a toast.
    class Error < StandardError; end

    ALREADY_SCHEDULED_MESSAGE = "Account deletion is already scheduled for this account."
    INVALID_RESTORE_MESSAGE = "This restore link is no longer valid. The deletion may already have been restored or completed."
    INACTIVE_PURGE_MESSAGE = "This scheduled deletion is no longer active."

    REASON_MESSAGES = {
      platform_staff: "Platform staff accounts cannot be deleted here.",
      system_account: "This is a platform system account and cannot be deleted here.",
      company_owner: "Company owners cannot delete their account here. Please contact support.",
      company_orders: "This account has company billing orders. Please contact support.",
      child_users: "This account manages other logins. Please contact support."
    }.freeze

    def self.schedule(...)
      new(...).schedule
    end

    def self.restore(...)
      new(...).restore
    end

    def self.purge(...)
      new(...).purge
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

    def initialize(user: nil, purge_user: nil)
      @user = user
      @purge_user = purge_user
    end

    # Phase 1: lock the account and start the undo window. Deliberately touches
    # nothing irreversible — person links, MFA, and appointments survive until
    # purge, which is what makes restore a plain cancellation.
    def schedule
      assert_eligible!(@user)
      raise Error, ALREADY_SCHEDULED_MESSAGE if @user.scheduled_for_deletion?

      purge = nil
      ActiveRecord::Base.transaction do
        company_ids = linked_company_ids(@user)
        purge = PurgeUser.create!(
          user: @user,
          company_id: company_ids.first,
          metadata: { "company_ids" => company_ids }
        )
        destroy_sessions!
      end

      UserMailer.with(purge_user: purge).account_deletion_scheduled.deliver_later
      purge
    end

    # Undo within the window: cancel the schedule row. Sessions stay destroyed;
    # the user signs in fresh afterwards.
    def restore
      raise Error, INVALID_RESTORE_MESSAGE unless @purge_user&.restorable?

      @purge_user.transaction do
        @purge_user.update!(
          status: :cancelled,
          cancelled_at: Time.current,
          locked_at: nil
        )
      end
      @purge_user
    end

    # Phase 2: the real hard delete, run by the purge worker once due.
    def purge
      purge = @purge_user
      raise Error, INACTIVE_PURGE_MESSAGE unless purge&.status_pending? || purge&.status_processing?

      # Idempotent: a previous attempt (or manual cleanup) already removed the
      # user — completing the row is the correct end state.
      if purge.user.nil?
        purge.update!(status: :completed, completed_at: Time.current, locked_at: nil)
        return purge
      end

      @user = purge.user
      assert_eligible!(@user)

      ActiveRecord::Base.transaction do
        company_ids = linked_company_ids(@user)

        unlink_person_records!
        scrub_credential_links!
        write_erasure_receipt!(company_ids)
        purge.update!(status: :completed, completed_at: Time.current, locked_at: nil, next_attempt_at: nil)

        @user.destroy!
      end
      purge
    end

    private
      def assert_eligible!(user)
        eligibility = self.class.eligibility(user: user)
        raise Error, REASON_MESSAGES.fetch(eligibility[:reason]) unless eligibility[:eligible]
      end

      def destroy_sessions!
        @user.sign_in_tokens.delete_all
        @user.sessions.find_each do |session|
          Rails.sync_cache.delete(CacheKeyService.session(session.id))
          session.destroy!
        end
        @user.update!(single_access_token: nil) if @user.single_access_token.present?
      end

      def linked_company_ids(user)
        employee_ids = Employee.where(user_id: user.id).pluck(:company_id)
        customer_ids = Customer.where(user_id: user.id).pluck(:company_id)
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
        scrub_system_referral_links!
      end

      # System referral linkage is basic personal data tied to the login:
      # the code/pool row, appointments on either side, and the allocation
      # ledger all die with the account. Credits already allocated into
      # company wallets stay (company money), but their wallet-log source
      # is nullified so no dangling pointer to the erased ledger remains.
      # Unallocated pool credits die with the referral row.
      def scrub_system_referral_links!
        allocation_ids = SystemReferralAllocation.joins(:system_referral)
                                                 .where(system_referrals: { user_id: @user.id })
                                                 .pluck(:id)
        if allocation_ids.any?
          CompanyWalletLog.where(source_type: "SystemReferralAllocation", source_id: allocation_ids)
                          .update_all(source_type: nil, source_id: nil)
        end

        SystemReferralAppointment.where(referred_user_id: @user.id).destroy_all
        SystemReferralAppointment.where(referrer_user_id: @user.id).destroy_all
        SystemReferral.where(user_id: @user.id).destroy_all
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
