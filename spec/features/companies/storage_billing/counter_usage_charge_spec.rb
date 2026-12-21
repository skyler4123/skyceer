# frozen_string_literal: true

require "rails_helper"

RSpec.feature "Storage billing via CounterUsageJob", type: :feature, js: true do
  let(:branch) { create(:branch) }
  let(:company) { branch.company }
  let(:owner) { company.user }

  before do
    sign_in(owner)

    page.execute_script("localStorage.clear()")

    company_data = JSON.parse(company.to_json).merge(
      "property_mappings" => company.property_mappings.reset.map { |pm| JSON.parse(pm.to_json) },
      "table_configs" => company.table_configs.reset.map { |tc| JSON.parse(tc.to_json) },
      "categories" => company.categories.reset.map { |c| JSON.parse(c.to_json) },
      "branches" => [],
      "departments" => [],
      "roles" => []
    )

    payload = {
      user: JSON.parse(owner.to_json),
      companies: [ company_data ],
      enums: {},
      employees: []
    }

    page.execute_script("localStorage.setItem('client_cache_data', arguments[0])", payload.to_json)
    page.execute_script("localStorage.setItem('client_cache_version', 'forced')")
    page.execute_script("document.cookie = 'client_cache_version=forced; path=/'")
  end

  # Deterministic wallet: zero everything, then promo 1,000 (docs/CREDIT_DEDUCTION.md §7).
  def seed_wallet!
    wallet = company.company_wallet
    wallet.update_columns(
      main_credit_balance: 0,
      promo_credit_balance: 0,
      subscription_credit_balance: 0
    )
    wallet.add_to!(balance: :promo, amount: 1_000)
    company.reload
  end

  # Real StoredFile row with file_size forced to the exact bytes under test.
  def seed_storage!(bytes)
    folder = Folder.create!(company: company, name: "Root")
    file = StoredFile.new(company: company, folder: folder, name: "big.png")
    attach_png(file)
    file.save!
    file.update_column(:file_size, bytes)
    file
  end

  def create_storage_log!(date:, total_bytes:, excess_bytes:, credits_due:, credits_charged:, skip_reason: nil)
    CompanyStorageUsageLog.create!(
      company: company,
      usage_date: date,
      scan_index: 0,
      scanned_at: Time.zone.local(date.year, date.month, date.day, 3, 0, 0),
      total_bytes: total_bytes,
      free_tier_bytes: STORAGE_FREE_TIER_BYTES,
      excess_bytes: excess_bytes,
      credits_per_gb_per_day: STORAGE_CREDITS_PER_GB_PER_DAY,
      scans_per_day: 1,
      credits_due: credits_due,
      credits_charged: credits_charged,
      skip_reason: skip_reason
    )
  end

  scenario "510 MB stored deducts 25 credits and the Usage page shows the lower promo balance" do
    seed_wallet!
    seed_storage!(510.megabytes)

    CounterUsageJob.perform_now
    CompanyUsageSyncJob.perform_now

    visit company_usage_path(company)

    expect(page).to have_content("Resource Logs", wait: 10)
    expect(page).to have_content(/promo credits/i)
    expect(page).to have_content("975")

    log = CompanyStorageUsageLog.find_by!(company: company)
    expect(log.total_bytes).to eq(510.megabytes)
    expect(log.credits_due).to eq(25)
    expect(log.credits_charged).to eq(25)
    expect(company.company_wallet.reload.promo_credit_balance).to eq(975)

    daily = CompanyDailyUsage.find_by!(company: company, usage_date: Date.current)
    expect(daily.total_credits).to eq(25)
  end

  scenario "255 MB stored floors to zero credits and the balance is unchanged" do
    seed_wallet!
    seed_storage!(255.megabytes)

    CounterUsageJob.perform_now
    CompanyUsageSyncJob.perform_now

    visit company_usage_path(company)

    expect(page).to have_content("Resource Logs", wait: 10)
    expect(page).to have_content(/promo credits/i)

    log = CompanyStorageUsageLog.find_by!(company: company)
    expect(log.credits_due).to eq(0)
    expect(log.credits_charged).to eq(0)
    expect(company.company_wallet.reload.promo_credit_balance).to eq(1_000)
    expect(CompanyDailyUsage.where(company: company)).to be_empty
  end

  scenario "shows storage history while Resource Logs keeps its empty state (no toggle)" do
    seed_wallet!
    seed_storage!(510.megabytes)
    CounterUsageJob.perform_now

    visit company_usage_path(company)

    expect(page).to have_content("Storage Logs", wait: 10)
    expect(page).to have_content("510.0 MB")
    expect(page).to have_content("260.0 MB")
    expect(page).to have_content("No resource charges yet")
    expect(page).to have_no_button("Enable Logging")
  end

  scenario "shows a skipped scan with a not-charged note" do
    seed_wallet!
    create_storage_log!(date: Date.current - 1, total_bytes: 510.megabytes,
      excess_bytes: 260.megabytes, credits_due: 25, credits_charged: 0, skip_reason: "company_suspended")

    visit company_usage_path(company)

    expect(page).to have_content("Storage Logs", wait: 10)
    expect(page).to have_content("510.0 MB")
    expect(page).to have_content("Suspended — not charged")
  end

  scenario "shows a storage empty state when no scan has run yet" do
    seed_wallet!

    visit company_usage_path(company)

    expect(page).to have_content("Storage Logs", wait: 10)
    expect(page).to have_content("No storage history yet")
    expect(page).to have_content("first 250 MB is free")
  end
end
