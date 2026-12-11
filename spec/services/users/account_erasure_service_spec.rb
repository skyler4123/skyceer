# frozen_string_literal: true

require "rails_helper"

RSpec.describe Users::AccountErasureService do
  let!(:company) { create(:company) }
  let!(:user) { create(:user) }
  let!(:employee) { create(:employee, company: company, user: user, name: "Normal User") }
  let!(:customer) { create(:customer, company: company, user: user) }
  let!(:payroll) { create(:payroll, company: company, employee: employee) }
  let!(:appointment) do
    CustomerUserAppointment.create!(company: company, customer: customer, user: user)
  end
  let!(:mfa_method) { UserMfaMethod.create!(user: user, method: :totp, secret: "x") }

  before do
    ConsentRecord.record_signup_acceptances!(user, locale: "en", source: "spec")
  end

  describe "success path" do
    it "erases only the User, unlinks person records, and keeps company data and proof rows" do
      ticket = CompanyTicket.create!(company: company, employee: employee, name: "Help")
      CompanyTicketComment.create_for!(ticket: ticket, employee: employee, message: "hi")

      receipt = nil
      expect {
        receipt = described_class.call(user: user)
      }.to change(User, :count).by(-1)

      expect(User.where(id: user.id)).to be_empty
      expect(employee.reload.user).to be_nil
      expect(employee.payrolls).to include(payroll)
      expect(customer.reload.user).to be_nil
      expect(CustomerUserAppointment.where(user_id: user.id)).to be_empty
      expect(UserMfaMethod.where(user_id: user.id)).to be_empty
      expect(CompanyTicketComment.count).to eq(1)

      expect(ConsentRecord.where(user_id: user.id).count).to eq(2)

      expect(receipt.request_type_erasure?).to be(true)
      expect(receipt.status_completed?).to be(true)
      expect(receipt.user_id).to eq(user.id)
      expect(receipt.completed_at).to be_present
      expect(receipt.metadata["company_ids"]).to include(company.id)
    end

    it "reports eligibility for a normal user" do
      result = described_class.eligibility(user: user)

      expect(result[:eligible]).to be(true)
      expect(result[:reason]).to be_nil
    end
  end

  describe "failure paths (no side effects)" do
    it "refuses a company owner" do
      owner = company.user

      expect(described_class.eligibility(user: owner)).to eq({ eligible: false, reason: :company_owner })
      expect {
        described_class.call(user: owner)
      }.to raise_error(Users::AccountErasureService::Error, /owner/)

      expect(owner.reload).to be_present
      expect(company.employees.find_by(business_type: "owner").user).to eq(owner)
    end

    it "refuses platform staff" do
      staff = create(:user, :admin)

      expect(described_class.eligibility(user: staff)).to eq({ eligible: false, reason: :platform_staff })
      expect {
        described_class.call(user: staff)
      }.to raise_error(Users::AccountErasureService::Error, /staff/)

      expect(staff.reload).to be_present
    end

    it "refuses a user with company orders" do
      create(:company_order, user: user)

      expect(described_class.eligibility(user: user)).to eq({ eligible: false, reason: :company_orders })
      expect {
        described_class.call(user: user)
      }.to raise_error(Users::AccountErasureService::Error, /orders/)

      expect(user.reload).to be_present
      expect(employee.reload.user).to eq(user)
    end

    it "refuses a user who manages child logins" do
      create(:user, parent_user: user)

      expect(described_class.eligibility(user: user)).to eq({ eligible: false, reason: :child_users })
      expect {
        described_class.call(user: user)
      }.to raise_error(Users::AccountErasureService::Error, /logins/)

      expect(user.reload).to be_present
    end
  end
end
