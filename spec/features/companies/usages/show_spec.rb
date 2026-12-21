# frozen_string_literal: true

require "rails_helper"

RSpec.feature "Usage logging toggle", type: :feature, js: true do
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

  scenario "usage log table renders an empty layout by default" do
    visit company_usage_path(company)

    expect(page).to have_content("Usage Logs", wait: 10)
    expect(page).to have_content("Enable logging to capture credit movements")
    expect(page).to have_button("Enable Logging")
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

    # 5 card tooltips + Daily Usage + Usage Logs section tooltips + refresh
    expect(page).to have_selector('[data-controller="tooltip"]', minimum: 6)
  end

  scenario "enabling logging records wallet movements and stopping clears the table" do
    seed_random_wallet!(company)

    visit company_usage_path(company)
    expect(page).to have_button("Enable Logging", wait: 10)

    click_button "Enable Logging"

    expect(page).to have_button("Stop Logging", wait: 10)
    expect(page).to have_selector("span", text: /recording · 05:/i)
    expect(page).to have_content("No activity captured yet")

    # Trigger a credit-consuming action while recording: creating a branch
    # charges its Resource Usage rate (1,000) into credit_cache and, while the
    # logging window is active, writes the opt-in detail row.
    create(:branch, company: company)

    expect(company.company_wallet.reload.company_usage_logs.exists?).to be true

    visit company_usage_path(company)
    expect(page).to have_button("Stop Logging", wait: 10)

    find('button[aria-label="Refresh"]').click

    expect(page).to have_selector("td", text: /branch/i, wait: 10)
    expect(page).to have_selector("td", text: /\A-1,000\z/)

    click_button "Stop Logging"

    expect(page).to have_button("Enable Logging", wait: 10)
    expect(page).to have_content("Enable logging to capture credit movements")
    expect(page).to have_no_selector("tbody tr")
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
