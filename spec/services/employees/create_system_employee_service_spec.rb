# frozen_string_literal: true

require "rails_helper"

RSpec.describe Employees::CreateSystemEmployeeService do
  around do |example|
    Company.skip_init = false
    example.run
  ensure
    Company.skip_init = true
  end

  let!(:system_record) { System.create!(code: "system_svc_spec", name: "Spec System") }
  let!(:system_company) { system_record.company }
  let!(:staff) { create(:user, :admin) }

  it "creates a system_employee linked to the staff user in the system company" do
    employee = nil
    expect {
      employee = described_class.call(user: staff)
    }.to change { Employee.where(company: system_company, user: staff).count }.by(1)

    expect(employee.company).to eq(system_company)
    expect(employee.user).to eq(staff)
    expect(employee.name).to eq(staff.name)
    expect(employee.email).to eq(staff.email)
    expect(employee.business_type).to eq("full_time")
    expect(employee).to be_system_employee
  end

  it "returns the existing system_employee on a second call without duplicating" do
    first = described_class.call(user: staff)

    expect {
      expect(described_class.call(user: staff)).to eq(first)
    }.not_to change(Employee, :count)
  end

  it "fails for a non-staff user and creates nothing" do
    normal = create(:user)

    expect {
      described_class.call(user: normal)
    }.to raise_error(Employees::Error, /platform staff/)

    expect(Employee.where(user: normal)).to be_empty
  end

  it "marks tenant employees as not system employees" do
    tenant_employee = create(:employee, user: nil)

    expect(tenant_employee).not_to be_system_employee
  end
end
