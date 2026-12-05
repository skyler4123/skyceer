require "rails_helper"

RSpec.feature "Companies::Employees Edit", type: :feature, js: true do
  let(:company) { create(:company) }
  let(:owner) { company.user }
  let(:branch) { create(:branch, company: company) }
  let!(:employee) { create(:employee, company: company, branch: branch, name: "Jordan Employee") }

  before do
    employee.category.default_property_mapping.update!(metadata: { "properties" => [
      { "key" => "property_string_1", "name" => "Cost Center", "type" => "string" },
      { "key" => "property_boolean_1", "name" => "Has Laptop", "type" => "boolean" }
    ] })
    employee.update!(property_string_1: "HQ", property_boolean_1: true)

    sign_in(owner)

    page.execute_script("localStorage.clear()")

    company_data = JSON.parse(company.to_json).merge(
      "property_mappings" => company.property_mappings.reset.map { |pm| JSON.parse(pm.to_json) },
      "table_configs" => company.table_configs.reset.map { |tc| JSON.parse(tc.to_json) },
      "categories" => company.categories.reset.map { |c| JSON.parse(c.to_json) },
      "branches" => company.branches.reset.map { |b| JSON.parse(b.to_json) },
      "departments" => [],
      "roles" => company.roles.reset.map { |r| JSON.parse(r.to_json) }
    )

    payload = {
      user: JSON.parse(owner.to_json),
      companies: [ company_data ],
      enums: {},
      employees: [ JSON.parse(employee.to_json) ]
    }

    page.execute_script("localStorage.setItem('client_cache_data', arguments[0])", payload.to_json)
    page.execute_script("localStorage.setItem('client_cache_version', 'forced')")
    page.execute_script("document.cookie = 'client_cache_version=forced; path=/'")
  end

  scenario "renders dynamic property names with their saved values" do
    visit edit_company_employee_path(company, employee)

    expect(page).to have_selector('input[name="employee[name]"]', wait: 10)
    expect(page).to have_content(/cost center/i)
    expect(page).to have_content(/has laptop/i)
    expect(page).not_to have_content(/undefined/i)

    expect(find("input[name='employee[property_string_1]']").value).to eq("HQ")
    expect(find("input[type='checkbox'][name='employee[property_boolean_1]']")).to be_checked
  end
end
