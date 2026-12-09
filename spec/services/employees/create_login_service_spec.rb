# frozen_string_literal: true

require "rails_helper"

RSpec.describe Employees::CreateLoginService, active_job: true do
  include ActiveJob::TestHelper
  include ActionMailer::TestHelper

  let!(:company) { create(:company) }
  let!(:owner) { company.user }
  let!(:owner_employee) { company.employees.find_by!(business_type: :owner) }

  let!(:employee) do
    Employee.create!(
      company: company,
      name: "Jane Doe",
      business_type: :full_time,
      email: "jane@example.com"
    )
  end

  before { ActionMailer::Base.deliveries.clear }

  describe "#call" do
    it "creates a verified company employee user, links it, and enqueues the invitation" do
      expect {
        described_class.new(employee: employee, actor_employee: owner_employee).call
      }.to change(User, :count).by(1)
        .and have_enqueued_mail(UserMailer, :invitation_instructions)

      user = employee.reload.user
      expect(user.email).to eq("jane@example.com")
      expect(user.system_role).to eq("company_employee")
      expect(user.verified).to be(true)
      expect(user.parent_user).to eq(owner)
      expect(user.password_digest).to be_present
    end

    it "links an existing user owned by the same owner without creating a second account" do
      existing = Seed::UserService.create(
        email: "jane@example.com",
        parent_user: owner,
        system_role: :company_employee
      )

      expect {
        described_class.new(employee: employee, actor_employee: owner_employee).call
      }.not_to change(User, :count)

      expect(employee.reload.user).to eq(existing)
    end

    it "reuses the same-owner user across a second company owned by the same owner" do
      existing = Seed::UserService.create(
        email: "jane@example.com",
        parent_user: owner,
        system_role: :company_employee
      )

      first_employee = employee
      described_class.new(employee: first_employee, actor_employee: owner_employee).call

      second_company = create(:company, user: owner)
      second_owner_employee = second_company.employees.find_by!(business_type: :owner)
      second_employee = Employee.create!(
        company: second_company,
        name: "Second Company Employee",
        business_type: :full_time,
        email: "jane@example.com"
      )

      expect {
        described_class.new(employee: second_employee, actor_employee: second_owner_employee).call
      }.not_to change(User, :count)

      expect(second_employee.reload.user).to eq(existing)
      expect(first_employee.reload.user).to eq(existing)
    end

    it "can skip the invitation email when the caller sends it after its own transaction" do
      expect {
        described_class.new(employee: employee, actor_employee: owner_employee).call(send_invitation: false)
      }.not_to have_enqueued_mail(UserMailer, :invitation_instructions)
    end

    it "rejects a user owned by a different owner" do
      other_owner = create(:user, :company_owner)
      Seed::UserService.create(
        email: "jane@example.com",
        parent_user: other_owner,
        system_role: :company_employee
      )

      expect {
        described_class.new(employee: employee, actor_employee: owner_employee).call
      }.to raise_error(Employees::Error, /another owner's account/)

      expect(employee.reload.user).to be_nil
    end

    it "rejects an unowned self-signup account" do
      Seed::UserService.create(
        email: "jane@example.com",
        system_role: :company_employee
      )

      expect {
        described_class.new(employee: employee, actor_employee: owner_employee).call
      }.to raise_error(Employees::Error, /not managed by this owner/)

      expect(employee.reload.user).to be_nil
    end

    it "rejects an existing account that is not a company employee login" do
      existing = Seed::UserService.create(
        email: "jane@example.com",
        parent_user: owner,
        system_role: :company_owner
      )

      expect {
        described_class.new(employee: employee, actor_employee: owner_employee).call
      }.to raise_error(Employees::Error, /cannot be used as an employee login/)

      expect(existing.reload.employees).not_to include(employee)
    end

    it "rejects a user already linked to another employee in the same company" do
      existing = Seed::UserService.create(
        email: "jane@example.com",
        parent_user: owner,
        system_role: :company_employee
      )
      create(:employee, company: company, user: existing, name: "Other Employee")

      expect {
        described_class.new(employee: employee, actor_employee: owner_employee).call
      }.to raise_error(Employees::Error, /already linked to another employee/)

      expect(employee.reload.user).to be_nil
    end

    it "rejects an employee that already has a login" do
      employee = create(:employee, company: company, name: "Already Linked")

      expect {
        described_class.new(employee: employee, actor_employee: owner_employee).call
      }.to raise_error(Employees::Error, /already has a login/)
    end

    it "rejects a blank email" do
      employee.update!(email: nil)

      expect {
        described_class.new(employee: employee, actor_employee: owner_employee).call
      }.to raise_error(Employees::Error, /Email is required/)
    end

    it "rejects a caller who is not the company owner" do
      non_owner = create(:employee, company: company, name: "Non Owner")

      expect {
        described_class.new(employee: employee, actor_employee: non_owner).call
      }.to raise_error(Employees::Error, /Only the company owner/)
    end

    it "rejects an employee from another company" do
      other_company = create(:company)
      other_owner_employee = other_company.employees.find_by!(business_type: :owner)

      expect {
        described_class.new(employee: employee, actor_employee: other_owner_employee).call
      }.to raise_error(Employees::Error, /does not belong to your company/)
    end
  end
end
