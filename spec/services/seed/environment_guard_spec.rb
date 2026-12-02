require "rails_helper"

RSpec.describe Seed::EnvironmentGuard do
  describe ".allowed?" do
    it "allows the test environment" do
      expect(described_class.allowed?).to be(true)
    end

    it "allows development" do
      expect(described_class.allowed?(env: "development")).to be(true)
    end

    it "rejects production" do
      expect(described_class.allowed?(env: "production")).to be(false)
    end

    it "rejects any other environment" do
      expect(described_class.allowed?(env: "staging")).to be(false)
    end
  end

  describe ".ensure_allowed!" do
    it "returns true in an allowed environment" do
      expect(described_class.ensure_allowed!).to be(true)
    end

    it "raises with the environment in the message" do
      expect {
        described_class.ensure_allowed!(env: "production")
      }.to raise_error(Seed::EnvironmentGuard::Error, /production/)
    end
  end
end
