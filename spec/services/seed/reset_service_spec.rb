require "rails_helper"

RSpec.describe Seed::ResetService do
  describe ".call" do
    before do
      # The index reset talks to Meilisearch over HTTP; keep the spec offline.
      allow(described_class).to receive(:reset_meilisearch_indexes)
    end

    it "purges Active Storage blobs and rows and keeps system rows" do
      system = System.create!(code: "system_global", name: "Reset Spec", country: :us, currency: :usd)
      company = Seed::CompanyService.new(
        user: create(:user, :company_owner), country: :us, business_type: :retail
      ).tap(&:save!)
      employee = create(:employee, company: company)
      attach_slot(employee, :avatar,
        upload_hash(png_bytes, filename: "avatar.png", content_type: "image/png"))
      expect(ActiveStorage::Blob.count).to be > 0

      described_class.call

      expect(System.where(id: system.id)).to exist
      expect(Company.where(id: company.id)).not_to exist
      expect(ActiveStorage::Blob.count).to eq(0)
      expect(ActiveStorage::Attachment.count).to eq(0)
    end
  end
end
