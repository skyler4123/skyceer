# frozen_string_literal: true

require "rails_helper"

RSpec.describe CompanyStorageUsageLog, type: :model do
  let(:company) { create(:company) }

  def valid_attrs(overrides = {})
    {
      company: company,
      usage_date: Date.new(2026, 12, 20),
      scan_index: 0,
      total_bytes: 510.megabytes,
      free_tier_bytes: 250.megabytes,
      excess_bytes: 260.megabytes,
      credits_per_gb_per_day: 100,
      scans_per_day: 1,
      credits_due: 25,
      credits_charged: 25,
      scanned_at: Time.zone.local(2026, 12, 20, 3, 0, 0)
    }.merge(overrides)
  end

  describe "success" do
    it "persists one company's one scan slot with rate snapshots" do
      log = described_class.create!(valid_attrs)

      expect(log.reload.company).to eq(company)
      expect(log.total_bytes).to eq(510.megabytes)
      expect(log.credits_due).to eq(25)
      expect(log.credits_charged).to eq(25)
      expect(log.credits_per_gb_per_day).to eq(100)
      expect(log.scans_per_day).to eq(1)
    end

    it "allows the same company on another date or scan slot" do
      described_class.create!(valid_attrs)

      expect(described_class.new(valid_attrs(usage_date: Date.new(2026, 12, 21)))).to be_valid
      expect(described_class.new(valid_attrs(scan_index: 1))).to be_valid
    end
  end

  describe "failures" do
    it "rejects a duplicate scan slot for the same company and date" do
      described_class.create!(valid_attrs)

      duplicate = described_class.new(valid_attrs)

      expect(duplicate).not_to be_valid
      expect(duplicate.errors[:usage_date]).to be_present
    end

    it "rejects negative byte and credit amounts" do
      log = described_class.new(valid_attrs(excess_bytes: -1))

      expect(log).not_to be_valid
      expect(log.errors[:excess_bytes]).to be_present
    end

    it "requires a usage_date and a scanned_at" do
      log = described_class.new(valid_attrs(usage_date: nil, scanned_at: nil))

      expect(log).not_to be_valid
      expect(log.errors[:usage_date]).to be_present
      expect(log.errors[:scanned_at]).to be_present
    end
  end
end
