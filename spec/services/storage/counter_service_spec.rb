# frozen_string_literal: true

require "rails_helper"

RSpec.describe Storage::CounterService do
  let(:company) { create(:company, :without_signup_promo) }
  let(:wallet) { company.company_wallet }
  let(:usage_date) { Date.new(2026, 12, 20) }
  let(:scanned_at) { Time.zone.local(2026, 12, 20, 3, 0, 0) }

  before { wallet.add_to!(balance: :promo, amount: 1_000) }

  # Real StoredFile row (tiny PNG) with file_size forced to the exact byte
  # count under test — SUM(file_size) is the counter input, the blob is not.
  def seed_storage(bytes)
    folder = Folder.create!(company: company, name: "Root")
    file = StoredFile.new(company: company, folder: folder, name: "big.png")
    attach_png(file)
    file.save!
    file.update_column(:file_size, bytes)
    file
  end

  def call_service(**kwargs)
    # The :without_signup_promo trait writes workflow_status via update_columns,
    # so the in-memory company can disagree with the DB row. The job loads
    # fresh rows (find_each), so reload here to match production inputs.
    company.reload
    described_class.call(company: company, usage_date: usage_date, scanned_at: scanned_at, **kwargs)
  end

  describe "success" do
    it "charges 25 credits for 510 MB (260 MB over the 250 MB free tier)" do
      seed_storage(510.megabytes)

      log = call_service

      expect(log.total_bytes).to eq(510.megabytes)
      expect(log.free_tier_bytes).to eq(250.megabytes)
      expect(log.excess_bytes).to eq(260.megabytes)
      expect(log.credits_due).to eq(25)
      expect(log.credits_charged).to eq(25)
      expect(log.skip_reason).to be_blank
      expect(wallet.reload.promo_credit_balance).to eq(975)
      expect(company.credit_usage_delta).to eq(25)
    end

    it "divides by scans_per_day before flooring when scans are raised to 2" do
      stub_const("STORAGE_SCANS_PER_DAY", 2)
      seed_storage(1274.megabytes)

      log = call_service

      expect(log.scans_per_day).to eq(2)
      expect(log.credits_due).to eq(50)
      expect(log.credits_charged).to eq(50)
      expect(wallet.reload.promo_credit_balance).to eq(950)
    end

    it "is idempotent per scan slot: a re-run returns the same log and charges once" do
      seed_storage(510.megabytes)

      first = call_service
      second = call_service

      expect(second.id).to eq(first.id)
      expect(CompanyStorageUsageLog.where(company: company).count).to eq(1)
      expect(wallet.reload.promo_credit_balance).to eq(975)
      expect(company.credit_usage_delta).to eq(25)
    end
  end

  describe "failures" do
    it "records due 0 and charges nothing at 255 MB (floor of 0.48 credits)" do
      seed_storage(255.megabytes)

      log = call_service

      expect(log.credits_due).to eq(0)
      expect(log.credits_charged).to eq(0)
      expect(wallet.reload.promo_credit_balance).to eq(1_000)
      expect(company.credit_usage_delta).to eq(0)
    end

    it "records the scan but skips deduction for a suspended company" do
      seed_storage(510.megabytes)
      # update_columns, not update!: the trait left this instance reading
      # "suspend" in memory, so update! would detect no change and the DB
      # row would stay active. call_service reloads before scanning.
      company.update_columns(workflow_status: Company.workflow_statuses[:suspend])

      log = call_service

      expect(log.credits_due).to eq(25)
      expect(log.credits_charged).to eq(0)
      expect(log.skip_reason).to eq("company_suspended")
      expect(wallet.reload.promo_credit_balance).to eq(1_000)
      expect(company.credit_usage_delta).to eq(0)
    end

    it "records the scan but skips deduction for a system company" do
      seed_storage(510.megabytes)
      System.create!(code: "SYS-#{SecureRandom.hex(4)}", company: company)

      log = call_service

      expect(log.credits_due).to eq(25)
      expect(log.credits_charged).to eq(0)
      expect(log.skip_reason).to eq("system_company")
      expect(wallet.reload.promo_credit_balance).to eq(1_000)
    end

    it "records the scan but skips deduction when the company has no wallet" do
      seed_storage(510.megabytes)
      wallet.destroy!
      company.reload

      log = call_service

      expect(log.credits_due).to eq(25)
      expect(log.credits_charged).to eq(0)
      expect(log.skip_reason).to eq("no_wallet")
    end
  end
end
