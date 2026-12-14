require "rails_helper"

# Init starter roles + ABAC grants per company business type.
# Guards the silent-skip trap in *_init_service.rb: a role must exist in the
# *_INIT_ROLES list AND have appointments from role_definitions, or it ends
# up created with no permissions (or never created at all).
RSpec.describe "init roles and grants" do
  around do |example|
    Company.skip_init = false
    example.run
  ensure
    Company.skip_init = true
  end

  def active_grant?(company, role_name, resource, action)
    role = company.roles.find_by(name: role_name)
    return false unless role

    policy = company.policies.find_by(resource: resource, action: action)
    return false unless policy

    appt = PolicyRoleAppointment.find_by(company: company, policy: policy, role: role)
    appt&.workflow_status == "active"
  end

  def expect_init_roles(company, names)
    names.each do |name|
      role = company.roles.find_by(name: name)
      expect(role).to be_present, "expected init role #{name}"

      has_active = PolicyRoleAppointment.where(company: company, role: role, workflow_status: :active).exists?
      expect(has_active).to be(true), "expected init role #{name} to hold at least one active grant"
    end
  end

  describe "retail init" do
    let(:company) { create(:company, business_type: :retail) }

    it "creates every starter role including the universal roles and Driver" do
      expect_init_roles(company, %w[
        Manager Cashier Seller Security Admin Doctor Therapist Consultant
        Accountant WarehouseKeeper Driver
      ])
    end

    it "grants Accountant invoice/payroll writes but no deletes" do
      expect(active_grant?(company, "Accountant", "Invoice", "create")).to be(true)
      expect(active_grant?(company, "Accountant", "Payroll", "update")).to be(true)
      expect(active_grant?(company, "Accountant", "Invoice", "delete")).to be(false)
      expect(active_grant?(company, "Accountant", "Payroll", "delete")).to be(false)
    end

    it "grants WarehouseKeeper stock writes but no stock delete" do
      expect(active_grant?(company, "WarehouseKeeper", "Stock", "create")).to be(true)
      expect(active_grant?(company, "WarehouseKeeper", "StockImport", "create")).to be(true)
      expect(active_grant?(company, "WarehouseKeeper", "Stock", "delete")).to be(false)
    end

    it "grants Driver order updates without creating orders" do
      expect(active_grant?(company, "Driver", "Order", "update")).to be(true)
      expect(active_grant?(company, "Driver", "Order", "create")).to be(false)
    end
  end

  describe "hospital init" do
    let(:company) { create(:company, business_type: :hospital) }

    it "creates every starter role including Security, Nurse, and Pharmacist" do
      expect_init_roles(company, %w[
        Receptionist Dentist DentalAssistant Hygienist Manager Admin
        Security Accountant WarehouseKeeper Nurse Pharmacist
      ])
    end

    it "grants Security facility reads for incident context" do
      expect(active_grant?(company, "Security", "Facility", "read")).to be(true)
      expect(active_grant?(company, "Security", "Ticket", "create")).to be(true)
    end

    it "denies Security access to patient health data and payroll" do
      expect(active_grant?(company, "Security", "Patient", "read")).to be(false)
      expect(active_grant?(company, "Security", "Appointment", "read")).to be(false)
      expect(active_grant?(company, "Security", "Payroll", "read")).to be(false)
      expect(active_grant?(company, "Security", "Invoice", "read")).to be(false)
      expect(active_grant?(company, "Security", "Employee", "read")).to be(false)
    end

    it "grants Nurse patient updates but Pharmacist only patient reads" do
      expect(active_grant?(company, "Nurse", "Patient", "update")).to be(true)
      expect(active_grant?(company, "Nurse", "Patient", "create")).to be(false)
      expect(active_grant?(company, "Pharmacist", "Patient", "read")).to be(true)
      expect(active_grant?(company, "Pharmacist", "Patient", "update")).to be(false)
    end

    it "grants Accountant payroll writes but no payroll delete" do
      expect(active_grant?(company, "Accountant", "Payroll", "create")).to be(true)
      expect(active_grant?(company, "Accountant", "Payroll", "delete")).to be(false)
    end
  end

  describe "hotel init" do
    let(:company) { create(:company, business_type: :hotel) }

    it "creates every starter role including Security, Waiter, and Engineer" do
      expect_init_roles(company, %w[
        Receptionist Housekeeper Concierge Chef Manager Admin
        Security Accountant WarehouseKeeper Waiter Engineer
      ])
    end

    it "grants Security facility/event reads without customer writes" do
      expect(active_grant?(company, "Security", "Facility", "read")).to be(true)
      expect(active_grant?(company, "Security", "Event", "read")).to be(true)
      expect(active_grant?(company, "Security", "Customer", "create")).to be(false)
      expect(active_grant?(company, "Security", "Customer", "read")).to be(false)
    end

    it "grants Waiter order creates and Engineer facility updates" do
      expect(active_grant?(company, "Waiter", "Order", "create")).to be(true)
      expect(active_grant?(company, "Waiter", "Order", "delete")).to be(false)
      expect(active_grant?(company, "Engineer", "Facility", "update")).to be(true)
    end

    it "grants WarehouseKeeper stock import creates but no deletes" do
      expect(active_grant?(company, "WarehouseKeeper", "StockImport", "create")).to be(true)
      expect(active_grant?(company, "WarehouseKeeper", "StockImport", "delete")).to be(false)
    end
  end

  describe "generic fallback init" do
    %i[restaurant education fitness].each do |business_type|
      context "for #{business_type} companies" do
        let(:company) { create(:company, business_type: business_type) }

        it "creates the universal starter roles with grants" do
          expect_init_roles(company, %w[Manager Admin Security Accountant WarehouseKeeper])
        end

        it "grants Security ticket creates but no patient or payroll access" do
          expect(active_grant?(company, "Security", "Ticket", "create")).to be(true)
          expect(active_grant?(company, "Security", "Patient", "read")).to be(false)
          expect(active_grant?(company, "Security", "Payroll", "read")).to be(false)
        end
      end
    end
  end
end
