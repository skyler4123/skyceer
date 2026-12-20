# frozen_string_literal: true

require "rails_helper"

RSpec.describe CounterUsageJob do
  def seed_storage(company, bytes)
    folder = Folder.create!(company: company, name: "Root")
    file = StoredFile.new(company: company, folder: folder, name: "big.png")
    attach_png(file)
    file.save!
    file.update_column(:file_size, bytes)
    file
  end

  def seed_wallet(company, promo)
    wallet = company.company_wallet
    wallet.update_columns(
      main_credit_balance: 0,
      promo_credit_balance: 0,
      subscription_credit_balance: 0
    )
    wallet.add_to!(balance: :promo, amount: promo)
    company.reload
  end

  describe "#perform" do
    it "charges an over-tier company and writes its scan log" do
      company = create(:company, :without_signup_promo)
      seed_wallet(company, 1_000)
      seed_storage(company, 510.megabytes)

      described_class.perform_now

      log = CompanyStorageUsageLog.find_by!(company: company)
      expect(log.scan_index).to eq(0)
      expect(log.credits_due).to eq(25)
      expect(log.credits_charged).to eq(25)
      expect(company.company_wallet.reload.promo_credit_balance).to eq(975)
    end

    it "writes scan_index 1 logs when called with slot 1" do
      company = create(:company, :without_signup_promo)
      seed_wallet(company, 1_000)
      seed_storage(company, 510.megabytes)

      described_class.perform_now(1)

      expect(CompanyStorageUsageLog.find_by!(company: company).scan_index).to eq(1)
    end

    it "skips disabled companies entirely (for_background_jobs scope)" do
      company = create(:company, :without_signup_promo)
      seed_wallet(company, 1_000)
      seed_storage(company, 510.megabytes)
      company.update_columns(workflow_status: Company.workflow_statuses[:disabled])

      described_class.perform_now

      expect(CompanyStorageUsageLog.where(company: company)).to be_empty
      expect(company.company_wallet.reload.promo_credit_balance).to eq(1_000)
    end

    it "logs the error and still processes other companies when one fails" do
      bad = create(:company, :without_signup_promo)
      good = create(:company, :without_signup_promo)
      seed_wallet(bad, 1_000)
      seed_wallet(good, 1_000)
      seed_storage(bad, 510.megabytes)
      seed_storage(good, 510.megabytes)

      allow(Storage::CounterService).to receive(:call) do |company:, usage_date:, scanned_at:, scan_index: 0|
        raise StandardError, "boom" if company.id == bad.id

        Storage::CounterService.new(company: company, usage_date: usage_date, scanned_at: scanned_at, scan_index: scan_index).call
      end
      allow(Rails.logger).to receive(:error)

      expect { described_class.perform_now }.not_to raise_error
      expect(Rails.logger).to have_received(:error).with(/CounterUsage.*company #{bad.id}: boom/)
      expect(CompanyStorageUsageLog.find_by!(company: good).credits_charged).to eq(25)
      expect(CompanyStorageUsageLog.where(company: bad)).to be_empty
    end
  end
end
