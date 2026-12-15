# frozen_string_literal: true

# Admin::SystemAdminsService — every platform staff identity and whether it
# can actually sign in, for the admin System Admins page.
#
# Why it exists: staff accounts are boot-provisioned from the
# SYSTEM_SUPER_ADMIN_EMAILS / SYSTEM_ADMIN_EMAILS allowlists
# (Seed::Global::StaffService, docs/AUTHENTICATION.md §9), and the boot pass
# mails a newly created account exactly once, in production only. Staff had
# no UI answer to "who is on the list, who is missing, whose invite can be
# resent?" — conflicts were only logged by user id.
#
# How it works: the universe is the union of the two allowlists (each email's
# expected role) and every staff-role User row (catches off-list rows the
# boot pass has not demoted yet). Status is authorization only — there is no
# invite-accepted timestamp in the schema — so it answers "can this account
# sign in?" rather than "did they accept?":
#
# - active          account exists and User#platform_staff? (role + list agree)
# - not_provisioned email allowlisted, no User row yet (created at next boot)
# - conflict        email allowlisted but held by a non-staff/wrong-role account
# - not_authorized  staff role in the DB, email on neither list
#
# Resend eligibility is the single source of truth for both the page's
# disabled buttons and the controller guard: only a provisioned staff
# account, and never a @system.com system/demo address (not a monitored
# inbox; system-company users are never mailed by design).
module Admin
  class SystemAdminsService
    STATUSES = %w[active not_provisioned conflict not_authorized].freeze
    SYSTEM_EMAIL_SUFFIX = "@system.com".freeze

    def self.resend_blocked_reason(user)
      return :not_active unless user.platform_staff?
      return :system_account if user.email.to_s.end_with?(SYSTEM_EMAIL_SUFFIX)

      nil
    end

    def initialize(status: nil)
      @status = status.to_s
    end

    def call
      rows = universe_rows
      { system_admins: filter_rows(rows), counts: counts_for(rows) }
    end

    private
      def filter_rows(rows)
        return rows unless STATUSES.include?(@status)

        rows.select { |row| row[:status] == @status }
      end

      def counts_for(rows)
        { "total" => rows.size }.merge(
          STATUSES.to_h { |status| [ status, rows.count { |row| row[:status] == status } ] }
        )
      end

      def universe_rows
        expected = expected_roles
        staff_emails = User.where(system_role: %i[super_admin admin]).pluck(:email)
        emails = expected.keys | staff_emails
        users_by_email = User.where(email: emails).index_by(&:email)
        ordered_emails = expected.keys + (emails - expected.keys).sort

        ordered_emails.map do |email|
          user = users_by_email[email]
          build_row(email: email, user: user, expected_role: expected[email])
        end
      end

      def expected_roles
        roles = {}
        SYSTEM_SUPER_ADMIN_EMAILS.each { |email| roles[email] = "super_admin" }
        SYSTEM_ADMIN_EMAILS.each { |email| roles[email] = "admin" }
        roles
      end

      def build_row(email:, user:, expected_role:)
        status = status_for(user: user, expected_role: expected_role)
        blocked_reason = blocked_reason_for(status: status, user: user)
        {
          id: user&.id,
          email: email,
          name: user&.name,
          expected_role: expected_role,
          actual_role: user&.system_role,
          status: status,
          resend_available: blocked_reason.nil?,
          resend_blocked_reason: blocked_reason,
          created_at: user&.created_at&.iso8601
        }
      end

      def status_for(user:, expected_role:)
        return "not_provisioned" if user.nil?
        return "active" if expected_role && user.platform_staff?
        return "conflict" if expected_role

        "not_authorized"
      end

      def blocked_reason_for(status:, user:)
        return status unless status == "active"

        self.class.resend_blocked_reason(user)&.to_s
      end
  end
end
