# spec/models/employee_spec.rb
require 'rails_helper'

RSpec.describe Employee, type: :model do
  describe "associations" do
    it { should belong_to(:company) }
    it { should belong_to(:branch).optional }
    it { should belong_to(:user).optional }
    it { should have_many(:employee_role_appointments).dependent(:destroy) }
    it { should have_many(:roles).through(:employee_role_appointments) }
    it { should have_many(:employee_service_appointments).dependent(:destroy) }
    it { should have_many(:services).through(:employee_service_appointments) }
    it { should have_many(:employee_employee_group_appointments).dependent(:destroy) }
    it { should have_many(:employee_groups).through(:employee_employee_group_appointments) }
    it { should have_many(:managed_employee_groups).class_name("EmployeeGroup").with_foreign_key(:manager_id).dependent(:nullify) }
    it { should have_many(:orders).dependent(:nullify) }
    it { should have_many(:department_employee_appointments).dependent(:destroy) }
    it { should have_many(:departments).through(:department_employee_appointments) }
    it { should have_many(:employee_tag_appointments).dependent(:destroy) }
    it { should have_many(:tags).through(:employee_tag_appointments) }
    it { should have_many(:attendance_balances).dependent(:destroy) }
    it { should have_many(:attendance_leaves).dependent(:destroy) }
  end

  describe "validations" do
    it { should validate_presence_of(:name) }
    it { should validate_presence_of(:business_type) }
  end

  describe "email" do
    it "normalizes to stripped lowercase" do
      company = create(:company)
      employee = Employee.new(company: company, name: "Normalized Email", business_type: :full_time)
      employee.email = "  Jane.Doe@Example.COM "

      expect(employee.email).to eq("jane.doe@example.com")
    end

    it "allows the same email in two different companies" do
      first = create(:company)
      second = create(:company)

      expect {
        Employee.create!(company: first, name: "First Company Person", business_type: :full_time, email: "shared@example.com")
        Employee.create!(company: second, name: "Second Company Person", business_type: :full_time, email: "shared@example.com")
      }.to change(Employee, :count).by(2)
    end

    it "rejects the same email twice in one company" do
      company = create(:company)
      Employee.create!(company: company, name: "First Person", business_type: :full_time, email: "duplicate@example.com")

      expect {
        Employee.create!(company: company, name: "Second Person", business_type: :full_time, email: "duplicate@example.com")
      }.to raise_error(ActiveRecord::RecordInvalid)
    end

    it "rejects an invalid email format" do
      company = create(:company)
      employee = Employee.new(company: company, name: "Bad Email", business_type: :full_time, email: "not-an-email")

      expect(employee).not_to be_valid
      expect(employee.errors[:email]).to include("is invalid")
    end

    it "allows multiple employees without an email in one company" do
      company = create(:company)

      expect {
        Employee.create!(company: company, name: "No Email One", business_type: :full_time)
        Employee.create!(company: company, name: "No Email Two", business_type: :full_time)
      }.to change(Employee, :count).by(2)
    end

    it "treats blank email strings as no email" do
      company = create(:company)
      first = Employee.create!(company: company, name: "Blank Email One", business_type: :full_time, email: "")
      second = Employee.create!(company: company, name: "Blank Email Two", business_type: :full_time, email: "   ")

      expect(first.reload.email).to be_nil
      expect(second.reload.email).to be_nil
    end
  end

  describe "enums" do
    it { should define_enum_for(:business_type).with_values(owner: 0, full_time: 1, part_time: 2, contractor: 3, intern: 4) }
    it { should define_enum_for(:lifecycle_status) }
    it { should define_enum_for(:workflow_status) }
  end

  describe "owner uniqueness validation" do
    let!(:company) { create(:company) }
    let!(:existing_owner) { company.employees.find_by(business_type: :owner) }

    context "when trying to create a second owner employee" do
      it "adds a validation error" do
        expect(existing_owner).to be_present
        second_owner = Employee.new(company: company, name: "Another Owner", business_type: :owner)
        expect(second_owner).not_to be_valid
        expect(second_owner.errors[:base]).to include("Only one owner employee is allowed per company.")
      end
    end

    context "when creating a non-owner employee" do
      it "allows creation" do
        non_owner = Employee.new(company: company, name: "Regular Employee", business_type: :full_time)
        expect(non_owner).to be_valid
      end
    end
  end

  describe "owner employee protection" do
    let!(:company) { create(:company) }
    let!(:owner_employee) { company.employees.find_by(business_type: :owner) }

    context "when trying to discard an owner employee" do
      it "does not discard and raises an error" do
        expect { owner_employee.discard! }.to raise_error(Discard::RecordNotDiscarded)
        owner_employee.reload
        expect(owner_employee.discarded?).to be_falsey
      end
    end

    context "when trying to discard a non-owner employee" do
      let!(:non_owner) { create(:employee, company: company, business_type: :full_time) }

      it "allows discard" do
        expect { non_owner.discard! }.not_to raise_error
        non_owner.reload
        expect(non_owner.discarded?).to be_truthy
      end
    end
  end
  it_behaves_like "property_mapping concern", Employee

  describe "cache keys" do
    it "writes the employee record under the service key" do
      employee = create(:employee)

      employee.send(:refresh_cache)

      expect(
        Rails.sync_cache.read(
          CacheKeyService.employee_record(user_id: employee.user_id, company_id: employee.company_id)
        )
      ).to be_present
    end

    it "removes the employee record key" do
      employee = create(:employee)
      employee.send(:refresh_cache)
      key = CacheKeyService.employee_record(user_id: employee.user_id, company_id: employee.company_id)

      employee.send(:remove_cache)

      expect(Rails.sync_cache.read(key)).to be_nil
    end
  end
end
