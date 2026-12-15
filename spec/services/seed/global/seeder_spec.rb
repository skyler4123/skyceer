require "rails_helper"

RSpec.describe Seed::Global::Seeder do
  describe ".ensure_all!" do
    it "creates the global systems and payment method catalogs" do
      described_class.ensure_all!

      expect(System.pluck(:code)).to include("system_global", "system_us", "system_vn")
      expect(System.where.not(company_id: nil).count).to eq(System.count)
      expect(PaymentMethod.count).to eq(10) # 5 methods x 2 countries
      expect(CompanyPaymentMethod.count).to eq(6) # 4 base + 2 mock
    end

    it "runs without route helpers (production draws routes after after_initialize)" do
      expect(Rails.application.routes).not_to receive(:url_helpers)

      described_class.ensure_all!

      expect(System.where.not(company_id: nil).count).to eq(3)
    end

    it "is idempotent" do
      described_class.ensure_all!

      expect {
        described_class.ensure_all!
      }.not_to change {
        [ System.count, User.count, Company.count, PaymentMethod.count, CompanyPaymentMethod.count ]
      }
    end

    it "creates boot-provisioned staff users but no demo companies or demo company owners" do
      described_class.ensure_all!

      expect(
        Company.where(name: [ "Grocery 1", "Grocery VN", "Smile Dental Center", "Sunrise Hotel" ])
      ).to be_empty
      expect(User.find_by(email: "super_admin_1@system.com")).to be_present
      expect(User.find_by(email: SKYCEER_SUPER_ADMIN_EMAILS.last)).to be_platform_super_admin
      expect(User.find_by(email: "user_1@company1.com")).to be_nil
    end

    it "keeps existing company data" do
      company = Seed::CompanyService.new(
        user: create(:user, :company_owner), country: :us, business_type: :retail
      ).tap(&:save!)

      described_class.ensure_all!

      expect(Company.where(id: company.id)).to exist
      expect(company.reload.company_wallet).to be_present
    end
  end
end
