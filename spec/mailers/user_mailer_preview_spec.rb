# frozen_string_literal: true

require "rails_helper"

# Dev previews (test/mailers/previews/user_mailer_preview.rb, docs/EMAIL_PREVIEW.md)
# render with fake data only and must never deliver mail or pick a real user.
RSpec.describe UserMailerPreview do
  subject(:preview) { described_class.new }

  before { ActionMailer::Base.deliveries.clear }

  it "renders the email verification preview for the fake preview user" do
    mail = preview.email_verification

    expect(mail.to).to eq([ "preview@example.com" ])
    expect(mail.subject).to eq("Verify your email")
    expect(mail.body.encoded).to include("Yes, use this email for my account")
    expect(mail.body.encoded).to match(/sid=[^"<\s]+/)
  end

  it "renders the password reset preview with the expiry copy" do
    mail = preview.password_reset

    expect(mail.to).to eq([ "preview@example.com" ])
    expect(mail.subject).to eq("Reset your password")
    expect(mail.body.encoded).to include("Reset my password")
    expect(mail.body.encoded).to match(/sid=[^"<\s]+/)
  end

  it "renders the passwordless preview with a token for the disposable preview user" do
    mail = preview.passwordless

    expect(mail.to).to eq([ "preview@example.com" ])
    expect(mail.subject).to eq("Your sign in link")
    sid = CGI.unescape(mail.body.encoded[/sid=([^"<\s]+)/, 1])
    expect(sid).to be_present
    expect(User.find_by(email: "preview@example.com").sign_in_tokens.find_signed(sid)&.user&.email)
      .to eq("preview@example.com")
  end

  it "renders the invitation preview with the example company" do
    mail = preview.invitation_instructions

    expect(mail.to).to eq([ "preview@example.com" ])
    expect(mail.subject).to eq("Set up your Example Co account")
    expect(mail.body.encoded).to include("Example Co")
    expect(mail.body.encoded).to match(/sid=[^"<\s]+/)
  end

  it "renders both account deletion previews" do
    scheduled = preview.account_deletion_scheduled
    reminder = preview.account_deletion_reminder

    expect(scheduled.to).to eq([ "preview@example.com" ])
    expect(scheduled.subject).to include("scheduled")
    expect(reminder.to).to eq([ "preview@example.com" ])
    expect(reminder.subject).to include("deleted soon")
    expect(scheduled.body.encoded).to match(/token=[^"<\s]+/)
    expect(reminder.body.encoded).to match(/token=[^"<\s]+/)
  end

  it "never delivers mail or sends to anyone but the fake preview user" do
    mails = [
      preview.email_verification,
      preview.password_reset,
      preview.passwordless,
      preview.invitation_instructions,
      preview.account_deletion_scheduled,
      preview.account_deletion_reminder
    ]

    expect(mails.map(&:to)).to all(eq([ "preview@example.com" ]))
    expect(ActionMailer::Base.deliveries).to be_empty
  end
end
