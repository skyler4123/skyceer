# spec/models/company_payment_method_appointment_spec.rb
require 'rails_helper'

RSpec.describe CompanyPaymentMethodAppointment, type: :model do
  describe "associations" do
    it { should belong_to(:payment_method) }
    it { should belong_to(:company) }
  end

  describe "validations" do
    it { should validate_presence_of(:name) }
    it { should validate_presence_of(:code) }
    it { should validate_presence_of(:business_type) }
  end

  describe "enums" do
    it { should define_enum_for(:lifecycle_status) }
    it { should define_enum_for(:workflow_status) }
    it { should define_enum_for(:business_type).with_values(online: 0, in_store: 1, recurring: 2) }
  end

  describe "lifecycle cascade" do
    let(:company) { create(:company) }
    let(:payment_method) { create(:payment_method) }

    before { company.update_column(:country, COUNTRY_CODES[:us]) }

    it "mirrors lifecycle_status changes to branch-level appointments" do
      company_appointment = CompanyPaymentMethodAppointment.create!(
        company: company,
        payment_method: payment_method,
        name: "Cash for #{company.name}",
        code: "CSH-#{SecureRandom.hex(4).upcase}",
        business_type: :in_store,
        lifecycle_status: :active
      )
      # New branches auto-inherit active company payments via Branch#initialize_payment_methods
      branch = create(:branch, company: company)
      branch_appointment = branch.branch_payment_method_appointments.find_by!(payment_method: payment_method)

      company_appointment.update!(lifecycle_status: :inactive)

      expect(branch_appointment.reload.lifecycle_status).to eq("inactive")
    end

    it "does not cascade to branch appointments of other payment methods" do
      other_payment_method = create(:payment_method)
      company_appointment = CompanyPaymentMethodAppointment.create!(
        company: company,
        payment_method: payment_method,
        name: "Cash for #{company.name}",
        code: "CSH-#{SecureRandom.hex(4).upcase}",
        business_type: :in_store,
        lifecycle_status: :active
      )
      CompanyPaymentMethodAppointment.create!(
        company: company,
        payment_method: other_payment_method,
        name: "Other for #{company.name}",
        code: "OTH-#{SecureRandom.hex(4).upcase}",
        business_type: :in_store,
        lifecycle_status: :active
      )
      branch = create(:branch, company: company)
      other_branch_appointment = branch.branch_payment_method_appointments.find_by!(payment_method: other_payment_method)

      company_appointment.update!(lifecycle_status: :inactive)

      expect(other_branch_appointment.reload.lifecycle_status).to eq("active")
    end
  end

  describe "external QR activation branch sync" do
    let(:company) { create(:company) }
    let(:external_pm) do
      create(:payment_method, strategy: :external_qr, payment_mode: :external_qr, country: COUNTRY_CODES[:us])
    end

    before { company.update_column(:country, COUNTRY_CODES[:us]) }

    def create_company_appointment(payment_method, code_prefix)
      CompanyPaymentMethodAppointment.create!(
        company: company, payment_method: payment_method,
        name: "#{payment_method.name} for #{company.name}",
        code: "#{code_prefix}-#{SecureRandom.hex(4).upcase}",
        business_type: :in_store, lifecycle_status: :inactive
      )
    end

    it "creates branch appointments for pre-existing branches when activated" do
      branch_a = create(:branch, company: company)
      branch_b = create(:branch, company: company)
      appointment = create_company_appointment(external_pm, "EXT")

      appointment.update!(lifecycle_status: :active)

      [ branch_a, branch_b ].each do |branch|
        branch_appointment = branch.branch_payment_method_appointments.find_by!(payment_method: external_pm)
        aggregate_failures do
          expect(branch_appointment.lifecycle_status).to eq("active")
          expect(branch_appointment.merchant_number).to be_nil
          expect(branch_appointment.merchant_name).to be_nil
          expect(branch_appointment.merchant_id).to be_nil
        end
      end
    end

    it "does not create missing branch appointments when activating a non-external method" do
      cash_pm = create(:payment_method, strategy: :cash, payment_mode: :cash, country: COUNTRY_CODES[:us])
      branch = create(:branch, company: company)
      appointment = create_company_appointment(cash_pm, "CSH")

      appointment.update!(lifecycle_status: :active)

      expect(branch.branch_payment_method_appointments.where(payment_method: cash_pm)).to be_empty
    end

    it "cascades deactivation to the synced branch appointments" do
      branch = create(:branch, company: company)
      appointment = create_company_appointment(external_pm, "EXT")
      appointment.update!(lifecycle_status: :active)
      branch_appointment = branch.branch_payment_method_appointments.find_by!(payment_method: external_pm)

      appointment.update!(lifecycle_status: :inactive)

      expect(branch_appointment.reload.lifecycle_status).to eq("inactive")
    end
  end

  describe "country code validation" do
    let(:company) { create(:company) }
    let(:payment_method) { create(:payment_method) }
    let(:country_us) { COUNTRY_CODES[:us] }
    let(:country_vn) { COUNTRY_CODES[:vn] }

    before do
      company.update_column(:country, country_us)
    end

    context "when country codes match" do
      before do
        payment_method.update_column(:country, country_us)
      end

      it "is valid" do
        appointment = build(:company_payment_method_appointment, company: company, payment_method: payment_method)
        expect(appointment).to be_valid
      end
    end

    context "when country codes do not match" do
      before do
        payment_method.update_column(:country, country_vn)
      end

      it "is invalid with a mismatch error" do
        appointment = build(:company_payment_method_appointment, company: company, payment_method: payment_method)
        expect(appointment).not_to be_valid
        expect(appointment.errors[:payment_method]).to include(
          "country (#{country_vn}) does not match company country (#{country_us})"
        )
      end
    end

    context "when payment_method is nil" do
      it "skips the validation" do
        appointment = CompanyPaymentMethodAppointment.new(company: company, payment_method: nil)
        appointment.valid?
        expect(appointment.errors[:payment_method]).not_to include(/country code/)
      end
    end
  end
end
