# frozen_string_literal: true

require "rails_helper"

RSpec.feature "Usage page resource logs", type: :feature, js: true do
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

  scenario "resource logs render an empty layout by default with no toggle" do
    visit company_usage_path(company)

    expect(page).to have_content("Resource Logs", wait: 10)
    expect(page).to have_content("No resource charges yet")
    expect(page).to have_no_button("Enable Logging")
    expect(page).to have_no_button("Stop Logging")
    expect(page).to have_no_selector("tbody tr")
  end

  scenario "summary cards show friendly labels with explanatory tooltips" do
    visit company_usage_path(company)

    expect(page).to have_content(/main credits/i, wait: 10)
    expect(page).to have_content(/promo credits/i)
    expect(page).to have_content(/used today/i)
    expect(page).to have_content(/pending credits/i)
    expect(page).to have_content(/used this month/i)

    expect(page).to have_no_content(/live delta/i)
    expect(page).to have_no_content(/monthly total/i)

    # 5 card tooltips + Daily Usage + Resource/Storage Logs section tooltips + refresh
    expect(page).to have_selector('[data-controller="tooltip"]', minimum: 6)
  end

  scenario "resource logs record settled charges with no toggle" do
    seed_random_wallet!(company)
    wallet = company.company_wallet
    # Deterministic baseline: discard pending charged by factory setup itself.
    CompanyCreditDeduction::ResourceUsageService::CHARGEABLE_TYPES.each { |t| wallet.claim_resource_usage!(t) }
    wallet.refresh_resource_pending_membership

    visit company_usage_path(company)
    expect(page).to have_content("Resource Logs", wait: 10)
    expect(page).to have_no_button("Enable Logging")
    expect(page).to have_no_button("Stop Logging")
    expect(page).to have_content("No resource charges yet")

    # Creating a branch charges pending (1,000); the settlement job writes the
    # always-on Resource Logs row. No logging window is involved.
    create(:branch, company: company)
    expect(company.company_wallet.pending_resource_total).to eq(RESOURCE_USAGE_RATES[:branch])

    CompanyResourceUsageSettlementJob.perform_now

    visit company_usage_path(company)
    expect(page).to have_no_button("Enable Logging")

    find('button[aria-label="Refresh"]').click

    expect(page).to have_selector("td", text: /resource usage/i, wait: 10)
    expect(page).to have_selector("td", text: /\A-1,000\z/)
    expect(page).to have_selector("td", text: /Resource usage settlement/)
    expect(page).to have_no_content("Branch ×1")
  end

  scenario "one settlement row expands to its per-resource breakdown" do
    seed_random_wallet!(company)
    wallet = company.company_wallet
    CompanyCreditDeduction::ResourceUsageService::CHARGEABLE_TYPES.each { |t| wallet.claim_resource_usage!(t) }
    wallet.refresh_resource_pending_membership

    create(:branch, company: company)
    create(:customer, company: company)
    expect(company.company_wallet.pending_resource_total).to eq(
      RESOURCE_USAGE_RATES[:branch] + RESOURCE_USAGE_RATES[:customer]
    )

    CompanyResourceUsageSettlementJob.perform_now

    visit company_usage_path(company)
    expect(page).to have_content("Resource Logs", wait: 10)
    expect(page).to have_selector("td", text: /\AResource Usage\z/, count: 1, wait: 10)
    expect(page).to have_selector("td", text: /\A-1,050\z/)
    expect(page).to have_no_content("Branch ×1")

    find('button[aria-label="Details"]').click

    expect(page).to have_content("Branch ×1", wait: 10)
    expect(page).to have_content("Customer ×1")
    expect(page).to have_selector("span", text: /\A-50\z/)
  end

  scenario "service, facility, and event creations settle as one priced settlement row" do
    seed_random_wallet!(company)
    wallet = company.company_wallet
    CompanyCreditDeduction::ResourceUsageService::CHARGEABLE_TYPES.each { |t| wallet.claim_resource_usage!(t) }
    wallet.refresh_resource_pending_membership

    Seed::ServiceService.create(company: company, branch: branch)
    create(:facility, company: company)
    create(:event, company: company)
    expect(company.company_wallet.pending_resource_total).to eq(
      RESOURCE_USAGE_RATES[:service] + RESOURCE_USAGE_RATES[:facility] + RESOURCE_USAGE_RATES[:event]
    )

    CompanyResourceUsageSettlementJob.perform_now

    visit company_usage_path(company)
    expect(page).to have_content("Resource Logs", wait: 10)
    expect(page).to have_selector("td", text: /\AResource Usage\z/, count: 1, wait: 10)
    expect(page).to have_selector("td", text: /\A-150\z/)
    expect(page).to have_no_content("Service ×1")

    find('button[aria-label="Details"]').click

    expect(page).to have_content("Service ×1", wait: 10)
    expect(page).to have_content("Facility ×1")
    expect(page).to have_content("Event ×1")
    expect(page).to have_selector("span", text: /\A-50\z/, minimum: 3)
  end

  scenario "shows plan credits before promo and main" do
    plan = if company.country == "vn"
      create(:company_subscription, :vn, :active, company: company)
    else
      create(:company_subscription, :active, company: company)
    end
    company.company_wallet.add_to!(balance: :subscription, amount: plan.credit_amount)

    visit company_usage_path(company)

    expect(page).to have_content(/plan credits/i, wait: 10)
    expect(page).to have_content(ActiveSupport::NumberHelper.number_to_delimited(plan.credit_amount), wait: 10)
    expect(page).to have_selector('[data-tooltip-html-value*="Plan credits"]')
    expect(page).to have_content(/promo credits/i)
    expect(page).to have_content(/main credits/i)
  end
end
