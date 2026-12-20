# frozen_string_literal: true

require "rails_helper"

RSpec.describe Seed::StorageUsageService do
  let(:company) { create(:company) }

  describe ".seed_for" do
    it "creates demo files totaling 510 MB across image, pdf, and archive categories" do
      described_class.seed_for(company: company)

      folder = Folder.find_by!(company: company, name: "Storage Demo")
      files = company.stored_files.where(folder: folder)

      expect(files.count).to eq(3)
      expect(files.sum(:file_size)).to eq(510.megabytes)
      expect(files.map { |f| StoredFile.file_category(f.content_type) }.sort_by(&:to_s))
        .to eq(%i[archive image pdf])
      expect(files.pluck(:name).sort).to eq(%w[backup.zip contract.pdf demo-photo.png])
    end

    it "creates 13 days of history ending yesterday (none today) with one skipped row" do
      described_class.seed_for(company: company)

      logs = company.company_storage_usage_logs.order(:usage_date)
      expect(logs.count).to eq(13)
      expect(logs.first.usage_date).to eq(Date.current - 13)
      expect(logs.last.usage_date).to eq(Date.current - 1)
      expect(CompanyStorageUsageLog.where(company: company, usage_date: Date.current)).to be_empty

      expect(logs.first.total_bytes).to eq(180.megabytes)
      expect(logs.first.credits_due).to eq(0)
      expect(logs.first.credits_charged).to eq(0)

      expect(logs.last.total_bytes).to eq(510.megabytes)
      expect(logs.last.credits_due).to eq(25)
      expect(logs.last.credits_charged).to eq(25)
      expect(logs.last.skip_reason).to be_blank

      skipped = logs.find_by!(usage_date: Date.current - 3)
      expect(skipped.skip_reason).to eq("company_suspended")
      expect(skipped.credits_due).to eq(25)
      expect(skipped.credits_charged).to eq(0)
    end

    it "is idempotent when called twice for the same company" do
      described_class.seed_for(company: company)
      counts_before = [ Folder.count, StoredFile.count, CompanyStorageUsageLog.count ]

      described_class.seed_for(company: company)

      expect([ Folder.count, StoredFile.count, CompanyStorageUsageLog.count ]).to eq(counts_before)
    end

    it "creates nothing when the environment guard rejects the run" do
      allow(Seed::EnvironmentGuard).to receive(:ensure_allowed!)
        .and_raise(Seed::EnvironmentGuard::Error, "Demo seeding is development/test only (RAILS_ENV=production).")

      expect { described_class.seed_for(company: company) }
        .to raise_error(Seed::EnvironmentGuard::Error)
      expect(Folder.where(company: company)).to be_empty
      expect(CompanyStorageUsageLog.where(company: company)).to be_empty
    end
  end
end
