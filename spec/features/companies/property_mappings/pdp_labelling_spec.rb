require 'rails_helper'

RSpec.feature "Property mapping personal-data labelling (PDP)", type: :feature, js: true do
  let(:company) { create(:company) }
  let(:owner) { company.user }
  let(:category) { create(:category, company: company, name: "Staff", resource_name: "employees") }
  let!(:mapping) do
    create(:property_mapping, company: company, category: category, name: "Staff Mapping",
      metadata: { "properties" => [
        { "key" => "property_string_1", "type" => "string", "name" => "Bank account" },
        { "key" => "property_string_2", "type" => "string", "name" => "Team" }
      ] })
  end

  before { sign_in(owner) }

  scenario "admin labels a field sensitive and the choice persists with a badge" do
    visit edit_company_property_mapping_path(company, mapping)

    row = find("tr[data-property-key='property_string_1']", wait: 10)
    within(row) { click_button "Configure" }

    expect(page).to have_content(/choose Sensitive personal data instead/)
    expect(page).to have_content(/bank, health, ID or salary data/)
    expect(find("select[name='property_mapping[metadata][properties][0][personal_data_class]']", wait: 10).value).to eq("none")
    within("[data-property-settings='property_string_1']") do
      tooltip_text = find("label[for='property_mapping_metadata_properties_0_personal_data_class'][data-tooltip-html-value]", wait: 10)[:"data-tooltip-html-value"]
      expect(tooltip_text).to include("What this field means")
    end

    select "Sensitive personal data", from: "property_mapping_metadata_properties_0_personal_data_class", wait: 10
    fill_in "property_mapping_metadata_properties_0_purpose", with: "Payroll payout"

    click_button "Save Changes"

    expect(page).to have_current_path(company_property_mapping_path(company, mapping), wait: 10)
    expect(mapping.reload.properties.first).to include("personal_data_class" => "sensitive", "purpose" => "Payroll payout")

    visit edit_company_property_mapping_path(company, mapping)
    row = find("tr[data-property-key='property_string_1']", wait: 10)
    within(row) do
      click_button "Configure"
    end
    expect(find("select[name='property_mapping[metadata][properties][0][personal_data_class]']", wait: 10).value).to eq("sensitive")
  end
end
