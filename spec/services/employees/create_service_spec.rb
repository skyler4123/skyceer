# frozen_string_literal: true

require "rails_helper"

RSpec.describe Employees::CreateService, active_job: true do
  include ActiveJob::TestHelper
  include ActionMailer::TestHelper

  let(:company) { create(:company) }
  let(:owner_employee) { company.employees.find_by!(business_type: :owner) }
  let(:role) { create(:role, company: company, name: "Shift Lead") }

  let(:attributes) do
    {
      name: "New Hire",
      email: "newhire@example.com",
      business_type: "full_time"
    }
  end

  before { ActionMailer::Base.deliveries.clear }

  describe "#call" do
    it "creates the employee, the role appointment, and the login together" do
      employee = nil

      expect {
        employee = described_class.call(
          company: company,
          attributes: attributes,
          actor_employee: owner_employee,
          role_id: role.id,
          create_login: true
        )
      }.to have_enqueued_mail(UserMailer, :invitation_instructions)

      expect(employee).to be_persisted
      expect(employee.reload.user.email).to eq("newhire@example.com")
      expect(employee.roles).to include(role)
      expect(employee.email).to eq("newhire@example.com")
    end

    it "creates an employee without a role or login" do
      employee = described_class.call(
        company: company,
        attributes: attributes,
        actor_employee: owner_employee
      )

      expect(employee).to be_persisted
      expect(employee.user).to be_nil
      expect(employee.roles).to be_empty
      expect(ActionMailer::Base.deliveries).to be_empty
    end

    it "rolls back the employee and role when login provisioning fails" do
      other_owner = create(:user, :company_owner)
      Seed::UserService.create(
        email: "newhire@example.com",
        parent_user: other_owner,
        system_role: :company_employee
      )

      expect {
        described_class.call(
          company: company,
          attributes: attributes,
          actor_employee: owner_employee,
          role_id: role.id,
          create_login: true
        )
      }.to raise_error(Employees::Error, /another owner's account/)

      expect(company.employees.find_by(name: "New Hire")).to be_nil
      expect(EmployeeRoleAppointment.joins(:role).where(roles: { name: "Shift Lead" })).to be_empty
    end

    it "rejects an unavailable role" do
      expect {
        described_class.call(
          company: company,
          attributes: attributes,
          actor_employee: owner_employee,
          role_id: SecureRandom.uuid
        )
      }.to raise_error(Employees::Error, /Selected role is not available/)

      expect(company.employees.find_by(name: "New Hire")).to be_nil
    end

    it "rejects the owner role" do
      owner_role = company.roles.find_by!(name: OWNER_BUSINESS_TYPE)

      expect {
        described_class.call(
          company: company,
          attributes: attributes,
          actor_employee: owner_employee,
          role_id: owner_role.id
        )
      }.to raise_error(Employees::Error, /Selected role is not available/)

      expect(company.employees.find_by(name: "New Hire")).to be_nil
    end

    it "rejects role assignment by a non-owner" do
      non_owner = create(:employee, company: company, name: "Non Owner")

      expect {
        described_class.call(
          company: company,
          attributes: attributes,
          actor_employee: non_owner,
          role_id: role.id
        )
      }.to raise_error(Employees::Error, /Only the company owner/)

      expect(company.employees.find_by(name: "New Hire")).to be_nil
    end

    it "rejects login creation by a non-owner" do
      non_owner = create(:employee, company: company, name: "Non Owner")

      expect {
        described_class.call(
          company: company,
          attributes: attributes,
          actor_employee: non_owner,
          create_login: true
        )
      }.to raise_error(Employees::Error, /Only the company owner/)

      expect(company.employees.find_by(name: "New Hire")).to be_nil
    end

    it "allows a non-owner to create a plain employee" do
      non_owner = create(:employee, company: company, name: "Non Owner")

      employee = described_class.call(
        company: company,
        attributes: attributes,
        actor_employee: non_owner
      )

      expect(employee).to be_persisted
      expect(employee.user).to be_nil
      expect(employee.roles).to be_empty
    end
  end
end
