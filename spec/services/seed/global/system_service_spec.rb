require "rails_helper"

RSpec.describe Seed::Global::SystemService do
  describe ".ensure_all!" do
    it "creates the three platform systems with their system companies" do
      described_class.ensure_all!

      systems = System.where(code: %w[system_global system_us system_vn])

      expect(systems.count).to eq(3)
      expect(systems.map { |system| system.company&.business_type }).to all(eq("system"))
    end

    it "is idempotent" do
      described_class.ensure_all!

      expect {
        described_class.ensure_all!
      }.not_to change {
        [ System.count, Company.count, User.count ]
      }
    end
  end
end
