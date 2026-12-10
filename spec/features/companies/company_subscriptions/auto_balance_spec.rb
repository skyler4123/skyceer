# frozen_string_literal: true

require "rails_helper"

RSpec.feature "Company subscription auto balance", type: :feature, js: true do
  include ActiveSupport::Testing::TimeHelpers

  let(:company) { create(:company, :without_signup_promo, country: :us, currency: :usd) }
  let(:owner) { company.user }
  let(:wallet) { company.company_wallet }

  let!(:active_plan) do
    create(:company_subscription, :active, company: company,
      starts_at: 31.days.ago, expiration_date: 1.minute.ago)
  end

  let!(:next_plan) do
    create(:company_subscription, :scheduled, company: company,
      starts_at: 1.minute.ago, expiration_date: 29.days.from_now)
  end

  before do
    wallet.add_to!(balance: :subscription, amount: 300)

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

  scenario "replaces the plan bucket with the next grant and shows it on Billing" do
    now = Time.current.change(usec: 0)

    travel_to(now) do
      CompanySubscriptions::AutoBalanceJob.perform_now(now)
    end

    expect(active_plan.reload.status).to eq("expired")
    expect(active_plan.credits_expired).to eq(300)
    expect(next_plan.reload.status).to eq("active")
    expect(wallet.reload.subscription_credit_balance).to eq(600_000)

    visit company_billing_path(company)

    expect(page).to have_content("Plan credits are used first", wait: 10)
    expect(page).to have_content("600,000", wait: 10)
    expect(page).to have_content("Expires", wait: 10)
    expect(page).to have_no_button("Subscribe")
  end
end
