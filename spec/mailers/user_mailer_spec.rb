# frozen_string_literal: true

require "rails_helper"

RSpec.describe UserMailer, type: :mailer do
  let(:company) { create(:company) }
  let(:user) do
    Seed::UserService.create(
      email: "invited@example.com",
      parent_user: company.user,
      system_role: :company_employee
    )
  end

  describe "#invitation_instructions" do
    it "sends the setup link to the invited user with the 15-minute expiry" do
      mail = described_class.with(user: user, company: company).invitation_instructions

      expect(mail.to).to eq([ "invited@example.com" ])
      expect(mail.subject).to eq("Set up your #{company.name} account")
      expect(mail.body.encoded).to include(company.name)
      expect(mail.body.encoded).to include("15 minutes")

      sid = CGI.unescape(mail.body.encoded[/sid=([^"<\s]+)/, 1])
      expect(sid).to be_present
      expect(User.find_by_token_for(:password_reset, sid)).to eq(user)
    end

    it "never includes the account password in the invitation mail" do
      mail = described_class.with(user: user, company: nil).invitation_instructions

      expect(mail.body.encoded).not_to include("Password@1234")
    end
  end

  describe "#password_reset" do
    it "sends from the system no-reply address" do
      mail = described_class.with(user: user).password_reset

      expect(mail.from).to eq([ "no-reply@skyceer.com" ])
      expect(mail[:from].decoded).to include("Skyceer <no-reply@skyceer.com>")
    end

    it "quotes the same 15-minute expiry without hardcoding 20 minutes" do
      mail = described_class.with(user: user).password_reset

      expect(mail.body.encoded).to include("15 minutes")
      expect(mail.body.encoded).not_to include("20 minutes")
    end
  end

  describe "account deletion mails" do
    let(:deleting_user) { create(:user) }
    let(:purge) { PurgeUser.create!(user: deleting_user) }

    it "sends a working restore link in the scheduled mail" do
      mail = described_class.with(purge_user: purge).account_deletion_scheduled

      expect(mail.to).to eq([ deleting_user.email ])
      expect(mail.subject).to include("scheduled")

      token = mail.body.encoded[/token=([^"<\s]+)/, 1]
      expect(token).to be_present
      expect(PurgeUser.find_by_token_for(:account_restore, token)).to eq(purge)
    end

    it "sends a working restore link in the reminder mail" do
      mail = described_class.with(purge_user: purge).account_deletion_reminder

      expect(mail.to).to eq([ deleting_user.email ])
      expect(mail.subject).to include("deleted soon")

      token = mail.body.encoded[/token=([^"<\s]+)/, 1]
      expect(PurgeUser.find_by_token_for(:account_restore, token)).to eq(purge)
    end
  end
end
