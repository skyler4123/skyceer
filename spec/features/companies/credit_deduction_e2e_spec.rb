# frozen_string_literal: true

require "rails_helper"

# Resource Usage E2E (docs/CREDIT_DEDUCTION.md): creating a priced resource
# charges credit_cache pending (visible immediately on the Usage page), and
# the 5-minute settlement job drains it into the wallet + daily/monthly usage.
RSpec.feature "Credit deduction E2E", type: :feature, js: true do
  include ActiveSupport::Testing::TimeHelpers

  let(:branch) { create(:branch) }
  let(:company) { branch.company }
  let(:owner) { company.user }

  # Fresh object per call: the settlement job runs in-process with its own
  # Company/Wallet instances, so a memoized wallet would go stale.
  def wallet
    company.company_wallet.reload
  end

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
      enums: {
        branch: {
          business_types: [
            { name: "Storefront", value: "storefront" },
            { name: "Warehouse", value: "warehouse" },
            { name: "Headquarters", value: "headquarters" }
          ],
          lifecycle_statuses: [],
          workflow_statuses: []
        }
      },
      employees: []
    }

    page.execute_script("localStorage.setItem('client_cache_data', arguments[0])", payload.to_json)
    page.execute_script("localStorage.setItem('client_cache_version', 'forced')")
    page.execute_script("document.cookie = 'client_cache_version=forced; path=/'")

    # Known baseline: company setup already created a branch + owner employee.
    CompanyCreditDeduction::ResourceUsageService::CHARGEABLE_TYPES.each { |t| wallet.claim_resource_usage!(t) }
    wallet.refresh_resource_pending_membership
  end

  def create_branch_via_ui(name)
    visit new_company_branch_path(company)
    expect(page).to have_selector('input[name="branch[name]"]', wait: 10)
    fill_in "branch[name]", with: name
    fill_in "branch[email]", with: "e2e-#{SecureRandom.hex(4)}@example.com"
    select "Warehouse", from: "branch[business_type]"
    click_button "Save Branch"
    expect(page).to have_content(name, wait: 10)
  end

  scenario "branch creation flows from credit_cache pending into wallet and usage tables after settlement" do
    snapshot = seed_random_wallet!(company, promo_range: 200..500, main_range: 200..500)

    travel_to(Time.zone.local(2026, 8, 18, 14, 5))
    begin
      create_branch_via_ui("E2E Branch")

      pending = nil
      10.times do
        pending = wallet.pending_resource_credits(:branch)
        break if pending == RESOURCE_USAGE_RATES[:branch]
        sleep 0.2
      end
      expect(pending).to eq(RESOURCE_USAGE_RATES[:branch])

      # Settled wallet untouched before the job runs; usage DB still empty.
      expect(wallet.promo_credit_balance).to eq(snapshot[:promo_start])
      expect(wallet.main_credit_balance).to eq(snapshot[:main_start])
      expect(CompanyDailyUsage.count).to eq(0)
      expect(CompanyMonthlyUsage.count).to eq(0)

      # Usage page already shows the pending charge in today's total.
      visit company_usage_path(company)
      expect(page).to have_content(/used today/i, wait: 10)
      expect(page).to have_content("1,000")
      expect(page).to have_content(/pending credits/i)

      CompanyResourceUsageSettlementJob.perform_now

      expect(wallet.pending_resource_total).to eq(0)
      expect(wallet.promo_credit_balance).to eq(0)
      expect(wallet.main_credit_balance).to eq(snapshot[:main_start] - (RESOURCE_USAGE_RATES[:branch] - snapshot[:promo_start]))

      daily = CompanyDailyUsage.find_by!(company: company, usage_date: Date.new(2026, 8, 18))
      expect(daily.hour_usage(14)).to eq(1_000)
      expect(daily.total_credits).to eq(1_000)

      monthly = CompanyMonthlyUsage.find_by!(company: company, usage_month: Date.new(2026, 8, 1))
      expect(monthly.day_usage(18)).to eq(1_000)
      expect(monthly.total_credits).to eq(1_000)

      # Usage page still correct after settlement (now from DB, not pending).
      visit company_usage_path(company)
      expect(page).to have_content(/used today/i, wait: 10)
      expect(page).to have_content("1,000")
    ensure
      travel_back
    end
  end

  scenario "multiple creates accumulate and settle as one aggregated deduction" do
    snapshot = seed_random_wallet!(company, promo_range: 300..600, main_range: 300..600)

    travel_to(Time.zone.local(2026, 8, 18, 14, 5))
    begin
      create_branch_via_ui("E2E Branch One")
      create_branch_via_ui("E2E Branch Two")

      pending = nil
      10.times do
        pending = wallet.pending_resource_credits(:branch)
        break if pending == 2 * RESOURCE_USAGE_RATES[:branch]
        sleep 0.2
      end
      expect(pending).to eq(2 * RESOURCE_USAGE_RATES[:branch])

      log_count_before = company.company_wallet_logs.where(change_type: :debit).count
      CompanyResourceUsageSettlementJob.perform_now

      # One aggregated settlement: promo drains to 0, main absorbs the rest,
      # exactly one debit log per bucket touched (promo + main).
      expect(wallet.pending_resource_total).to eq(0)
      expect(wallet.promo_credit_balance).to eq(0)
      expect(wallet.main_credit_balance).to eq(snapshot[:main_start] - (2 * RESOURCE_USAGE_RATES[:branch] - snapshot[:promo_start]))
      expect(company.company_wallet_logs.where(change_type: :debit).count - log_count_before).to eq(2)

      log = company.company_wallet_logs.where(change_type: :debit).order(:id).last
      expect(log.metadata["breakdown"]).to eq("branch" => { "credits" => 2_000, "count" => 2 })

      daily = CompanyDailyUsage.find_by!(company: company, usage_date: Date.new(2026, 8, 18))
      expect(daily.total_credits).to eq(2_000)
    ensure
      travel_back
    end
  end

  scenario "settlement spends plan credits before promo and main" do
    plan = if company.country == "vn"
      create(:company_subscription, :vn, :active, company: company)
    else
      create(:company_subscription, :active, company: company)
    end
    wallet.update_columns(main_credit_balance: 0, promo_credit_balance: 0, subscription_credit_balance: 0)
    wallet.add_to!(balance: :subscription, amount: plan.credit_amount)
    wallet.add_to!(balance: :promo, amount: 100)
    wallet.add_to!(balance: :main, amount: 100)

    travel_to(Time.zone.local(2026, 8, 18, 14, 5))
    begin
      create_branch_via_ui("E2E Plan Branch")

      CompanyResourceUsageSettlementJob.perform_now

      expect(wallet.reload.subscription_credit_balance).to eq(plan.credit_amount - RESOURCE_USAGE_RATES[:branch])
      expect(wallet.promo_credit_balance).to eq(100)
      expect(wallet.main_credit_balance).to eq(100)
    ensure
      travel_back
    end
  end
end
