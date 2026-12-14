require "rails_helper"

RSpec.describe Seed::InitService do
  let(:company_user) { create(:user, :company_owner) }

  def company_for(business_type)
    Seed::CompanyService.new(user: company_user, country: :us, business_type: business_type).tap(&:save!)
  end

  before do
    allow(Seed::TaxService).to receive(:ensure_neutral_code!)
    allow(Seed::OperationService).to receive(:seed_defaults!)
  end

  describe ".call" do
    {
      retail: Seed::RetailInitService,
      hospital: Seed::HospitalInitService,
      hotel: Seed::HotelInitService,
      restaurant: Seed::GenericInitService,
      education: Seed::GenericInitService,
      fitness: Seed::GenericInitService
    }.each do |business_type, init_service|
      it "dispatches #{business_type} companies to #{init_service}" do
        company = company_for(business_type)
        allow(init_service).to receive(:call)
        allow(company).to receive(:setup_payment_method_appointments)

        described_class.call(company: company)

        expect(init_service).to have_received(:call).with(company: company)
      end
    end

    it "runs the shared init steps for every business type" do
      company = company_for(:retail)
      allow(Seed::RetailInitService).to receive(:call)
      allow(company).to receive(:setup_payment_method_appointments)

      described_class.call(company: company)

      expect(Seed::TaxService).to have_received(:ensure_neutral_code!).with(company: company)
      expect(Seed::OperationService).to have_received(:seed_defaults!).with(company: company)
      expect(company).to have_received(:setup_payment_method_appointments)
    end

    it "does not dispatch business-type init for system companies" do
      company = company_for(:system)
      allow(Seed::RetailInitService).to receive(:call)
      allow(Seed::HospitalInitService).to receive(:call)
      allow(Seed::HotelInitService).to receive(:call)
      allow(Seed::GenericInitService).to receive(:call)
      allow(company).to receive(:setup_payment_method_appointments)

      described_class.call(company: company)

      expect(Seed::RetailInitService).not_to have_received(:call)
      expect(Seed::HospitalInitService).not_to have_received(:call)
      expect(Seed::HotelInitService).not_to have_received(:call)
      expect(Seed::GenericInitService).not_to have_received(:call)
    end
  end
end
