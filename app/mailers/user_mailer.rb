class UserMailer < ApplicationMailer
  SIGN_IN_TOKEN_EXPIRY = 1.day

  def password_reset
    @user = params[:user]
    @expiry_minutes = PASSWORD_RESET_TOKEN_EXPIRY.in_minutes.to_i
    @signed_id = @user.generate_token_for(:password_reset)

    mail to: @user.email, subject: "Reset your password"
  end

  def email_verification
    @user = params[:user]
    @signed_id = @user.generate_token_for(:email_verification)

    mail to: @user.email, subject: "Verify your email"
  end

  def passwordless
    @user = params[:user]
    @signed_id = @user.sign_in_tokens.create.signed_id(expires_in: SIGN_IN_TOKEN_EXPIRY)

    mail to: @user.email, subject: "Your sign in link"
  end

  def account_deletion_scheduled
    @purge_user = params[:purge_user]
    @user = @purge_user.user
    @signed_id = @purge_user.generate_token_for(:account_restore)
    @purge_at = @purge_user.purge_at

    mail to: @user.email, subject: "Your Skyceer account deletion is scheduled"
  end

  def account_deletion_reminder
    @purge_user = params[:purge_user]
    @user = @purge_user.user
    @signed_id = @purge_user.generate_token_for(:account_restore)
    @purge_at = @purge_user.purge_at

    mail to: @user.email, subject: "Your Skyceer account will be deleted soon"
  end

  # Sent when an owner provisions a login for an employee (or resends it).
  # The account already exists with an unguessable random password; this link
  # is the only way for the employee to set a usable password.
  def invitation_instructions
    @user = params[:user]
    @company = params[:company]
    @expiry_minutes = PASSWORD_RESET_TOKEN_EXPIRY.in_minutes.to_i
    @signed_id = @user.generate_token_for(:password_reset)

    subject = @company.present? ? "Set up your #{@company.name} account" : "Set up your Skyceer account"
    mail to: @user.email, subject: subject
  end
end
