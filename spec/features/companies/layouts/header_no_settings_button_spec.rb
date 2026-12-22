# frozen_string_literal: true

require "rails_helper"

RSpec.feature "Company header has no dead settings button", type: :feature, js: true do
  let(:company) { create(:company) }
  let(:owner) { company.user }

  before do
    sign_in(owner)
    seed_client_cache!
  end

  def seed_client_cache!
    page.execute_script("localStorage.clear()")

    company_data = JSON.parse(company.to_json).merge(
      "property_mappings" => [],
      "table_configs" => [],
      "categories" => [],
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

  scenario "renders the header without a placeholder settings gear before the avatar" do
    visit company_dashboards_path(company)

    # Positive controls: the header (and the avatar that follows the old
    # gear button) rendered, so the absence assertion below is not vacuous.
    expect(page).to have_selector("a[aria-label='Help Center']", wait: 10)
    expect(page).to have_selector("header [data-controller='avatar']", visible: :all)

    expect(page).to have_no_selector(
      "header span.material-symbols-outlined",
      text: "settings",
      visible: :all
    )
  end
end
