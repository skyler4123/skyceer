require 'rails_helper'

RSpec.feature "Dynamic sensitive-field notices (PDP)", type: :feature, js: true do
  let(:company) { create(:company) }
  let(:owner) { company.user }

  def seed_client_cache!
    page.execute_script("localStorage.clear()")
    company_data = JSON.parse(company.to_json).merge(
      "property_mappings" => company.property_mappings.reset.map { |pm| JSON.parse(pm.to_json) },
      "table_configs" => company.table_configs.reset.map { |tc| JSON.parse(tc.to_json) },
      "categories" => company.categories.reset.map { |c| JSON.parse(c.to_json) },
      "branches" => [], "departments" => [], "roles" => []
    )
    payload = { user: JSON.parse(owner.to_json), companies: [ company_data ], enums: {}, employees: [] }
    page.execute_script("localStorage.setItem('client_cache_data', arguments[0])", payload.to_json)
    page.execute_script("localStorage.setItem('client_cache_version', 'forced')")
    page.execute_script("document.cookie = 'client_cache_version=forced; path=/'")
  end

  scenario "employees index shows the sensitive-fields notice for a person category" do
    employee = create(:employee, company: company)
    employee.category.default_property_mapping.update!(metadata: { "properties" => [
      { "key" => "property_string_1", "name" => "Bank account", "type" => "string", "personal_data_class" => "sensitive" }
    ] })

    sign_in(owner)
    visit company_employees_path(company)

    expect(page).to have_selector('table', wait: 10)
    expect(page).to have_content(/Sensitive fields are protected/)
    export_tooltip = find('button[data-action*="exportCSV"]', wait: 10)[:"data-tooltip-html-value"]
    expect(export_tooltip).to include("Sensitive values are masked")
  end

  scenario "products index shows no notice for an unlabelled product field" do
    product = create(:product, company: company)
    product.category.default_property_mapping.update!(metadata: { "properties" => [
      { "key" => "property_string_1", "name" => "Skin Type", "type" => "string" }
    ] })

    sign_in(owner)
    visit company_products_path(company)

    expect(page).to have_selector('table', wait: 10)
    expect(page).to have_no_content(/Sensitive fields are protected/)
  end

  scenario "property mapping editor shows the notice for a sensitive employee field" do
    category = create(:category, company: company, name: "Staff", resource_name: "employees")
    mapping = create(:property_mapping, company: company, category: category, name: "Staff Mapping",
      metadata: { "properties" => [
        { "key" => "property_string_1", "type" => "string", "name" => "Bank account", "personal_data_class" => "sensitive" }
      ] })

    sign_in(owner)
    visit edit_company_property_mapping_path(company, mapping)

    expect(page).to have_content(/Sensitive fields are protected/, wait: 10)
  end

  scenario "employee form reminds about sensitive fields under Properties" do
    employee = create(:employee, company: company)
    employee.category.default_property_mapping.update!(metadata: { "properties" => [
      { "key" => "property_string_1", "name" => "Bank account", "type" => "string", "personal_data_class" => "sensitive" }
    ] })

    sign_in(owner)
    seed_client_cache!
    visit new_company_employee_path(company, category_id: employee.category_id)

    expect(page).to have_content(/Sensitive fields stay hidden in lists/, wait: 10)
  end

  scenario "employees index shows the default-none reminder when no field is labelled sensitive" do
    employee = create(:employee, company: company)
    employee.category.default_property_mapping.update!(metadata: { "properties" => [
      { "key" => "property_string_1", "name" => "Cost Center", "type" => "string" }
    ] })

    sign_in(owner)
    visit company_employees_path(company)

    expect(page).to have_selector('table', wait: 10)
    expect(page).to have_content(/No fields are labelled sensitive in this category yet/)
    expect(page).to have_content(/treated as not personal data by default/)
    expect(page).to have_no_content(/Sensitive fields are protected/)
  end

  scenario "table config editor badges sensitive columns and disables their search/filter controls" do
    category = Seed::CategoryService.find_or_create_for(company: company, resource_name: "employees")
    mapping = category.default_property_mapping
    mapping.update!(metadata: { "properties" => [
      { "key" => "property_string_1", "name" => "Bank account", "type" => "string", "personal_data_class" => "sensitive" },
      { "key" => "property_integer_1", "name" => "Team size", "type" => "integer", "personal_data_class" => "none" }
    ] })
    mapping.table_configs.destroy_all
    config = TableConfig.create!(company: company, category: category, property_mapping: mapping,
      resource_name: "employees", name: "Employees Grid",
      metadata: { "columns" => [
        { "key" => "name", "name" => "Name", "visible" => true },
        { "key" => "property_string_1", "name" => "Bank account", "visible" => false, "search" => true },
        { "key" => "property_integer_1", "name" => "Team size", "visible" => true }
      ] })

    sign_in(owner)
    seed_client_cache!

    visit edit_company_table_config_path(company, config)

    expect(page).to have_content(/Sensitive fields are protected/, wait: 10)
    within('[data-column-row="property_string_1"]') do
      expect(page).to have_content(/Sensitive/i)
      expect(page).to have_no_selector("#col-search-property_string_1")
      visible_tooltip = find("#col-visible-property_string_1")[:"data-tooltip-html-value"]
      expect(visible_tooltip).to include("Sensitive column")
    end
    within('[data-column-row="property_integer_1"]') do
      expect(page).to have_no_content(/Sensitive/i)
    end
  end
end
