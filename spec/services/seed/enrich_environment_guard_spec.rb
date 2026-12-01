require "rails_helper"

RSpec.describe "enrich seeding environment guard" do
  [
    Seed::RetailEnrichService,
    Seed::HospitalEnrichService,
    Seed::HotelEnrichService
  ].each do |service|
    it "#{service} aborts before seeding when the environment is not allowed" do
      allow(Seed::EnvironmentGuard).to receive(:ensure_allowed!).and_raise(Seed::EnvironmentGuard::Error)
      allow_any_instance_of(service).to receive(:seeding)

      expect {
        service.new(user: build_stubbed(:user))
      }.to raise_error(Seed::EnvironmentGuard::Error)
      expect(Company.count).to eq(0)
    end
  end
end
