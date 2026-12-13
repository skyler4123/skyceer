require "rails_helper"

RSpec.feature "Init roles on Companies::Roles Management", type: :feature, js: true do
  around do |example|
    Company.skip_init = false
    example.run
  ensure
    Company.skip_init = true
  end

  let(:company) { create(:company, business_type: :hospital) }
  let(:owner) { company.user }

  before do
    sign_in(owner)

    page.execute_script("localStorage.clear()")

    company_data = JSON.parse(company.to_json).merge(
      "property_mappings" => [],
      "table_configs" => [],
      "categories" => [],
      "branches" => [],
      "departments" => [],
      "roles" => company.roles.reset.map { |r| JSON.parse(r.to_json) }
    )

    page.execute_script("localStorage.setItem('client_cache_data', arguments[0])",
      { user: JSON.parse(owner.to_json), companies: [ company_data ], enums: {}, employees: [] }.to_json)
    page.execute_script("localStorage.setItem('client_cache_version', 'forced')")
    page.execute_script("document.cookie = 'client_cache_version=forced; path=/'")
  end

  scenario "new hospital company lists starter roles including Security with paired tags" do
    visit company_roles_path(company)

    expect(page).to have_selector("table", wait: 10)

    %w[Security Accountant WarehouseKeeper Nurse Pharmacist].each do |role_name|
      expect(page).to have_content(role_name)
      expect(page).to have_content("All #{role_name}")
    end
  end
end
