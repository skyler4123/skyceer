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
  end

  describe "#password_reset" do
    it "quotes the same 15-minute expiry without hardcoding 20 minutes" do
      mail = described_class.with(user: user).password_reset

      expect(mail.body.encoded).to include("15 minutes")
      expect(mail.body.encoded).not_to include("20 minutes")
    end
  end
end
