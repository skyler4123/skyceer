# frozen_string_literal: true

# Dev-only browser previews of every UserMailer email, rendered with fake
# data at /rails/mailers/user_mailer/... (see docs/EMAIL_PREVIEW.md).
#
# Rendering a preview never delivers mail. It must never be pointed at real
# addresses or production data, and only runs where Action Mailer previews
# are enabled (development by default).
#
# Token generation works on unsaved records for email verification, password
# reset, invitation, and account deletion, so those previews use a purely
# in-memory user. Passwordless sign-in is the exception: the mailer creates
# a SignInToken row, which requires a persisted user — that one preview
# lazily creates the disposable preview@example.com account in the local
# development database only.
class UserMailerPreview < ActionMailer::Preview
  def email_verification
    UserMailer.with(user: preview_user).email_verification
  end

  def password_reset
    UserMailer.with(user: preview_user).password_reset
  end

  def passwordless
    UserMailer.with(user: persisted_preview_user).passwordless
  end

  def invitation_instructions
    UserMailer.with(user: preview_user, company: preview_company).invitation_instructions
  end

  def account_deletion_scheduled
    UserMailer.with(purge_user: preview_purge_user).account_deletion_scheduled
  end

  def account_deletion_reminder
    UserMailer.with(purge_user: preview_purge_user).account_deletion_reminder
  end

  private
    def preview_user
      @preview_user ||= begin
        user = User.new(email: "preview@example.com")
        user.password = "PreviewPassword123!"
        user
      end
    end

    # Only passwordless needs a persisted user (see class comment). The
    # account is disposable local-dev data: delete the User row to reset it.
    def persisted_preview_user
      @persisted_preview_user ||= User.find_or_create_by!(email: "preview@example.com") do |user|
        user.password = "PreviewPassword123!"
        user.system_role = :company_employee
      end
    end

    def preview_company
      @preview_company ||= Company.new(name: "Example Co")
    end

    def preview_purge_user
      @preview_purge_user ||= PurgeUser.new(user: preview_user, purge_at: 30.days.from_now)
    end
end
