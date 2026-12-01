require "rails_helper"

RSpec.describe Seed::ResetService do
  describe ".call" do
    before do
      # The index reset talks to Meilisearch over HTTP; keep the spec offline.
      allow(described_class).to receive(:reset_meilisearch_indexes)
    end

    it "deletes company data and keeps system rows" do
      system = System.create!(code: "system_reset_spec", name: "Reset Spec", country: :us, currency: :usd)
      company = Seed::CompanyService.new(
        user: create(:user, :company_owner), country: :us, business_type: :retail
      ).tap(&:save!)

      described_class.call

      expect(System.where(id: system.id)).to exist
      expect(Company.where(id: company.id)).not_to exist
    end
  end
end
