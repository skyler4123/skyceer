require "rails_helper"

RSpec.feature "Companies::Employees Edit", type: :feature, js: true, active_job: true do
  include ActiveJob::TestHelper

  let(:company) { create(:company) }
  let(:owner) { company.user }
  let(:branch) { create(:branch, company: company) }
  let!(:employee) { create(:employee, company: company, branch: branch, name: "Jordan Employee") }
  let!(:employee_without_login) do
    Employee.create!(
      company: company,
      branch: branch,
      name: "No Login Employee",
      business_type: :full_time,
      email: "later.login@example.com"
    )
  end

  before do
    ActionMailer::Base.deliveries.clear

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

  scenario "updates the work email without changing the login email" do
    original_login_email = employee.user.email

    visit edit_company_employee_path(company, employee)
    expect(page).to have_selector('input[name="employee[email]"]', wait: 10)

    fill_in "employee[email]", with: "new.work@example.com"
    click_button "Save Changes"

    expect(page).to have_current_path(company_employee_path(company, employee), wait: 10)
    expect(employee.reload.email).to eq("new.work@example.com")
    expect(employee.user.reload.email).to eq(original_login_email)
  end

  scenario "resends the invitation email for an employee with a login" do
    visit edit_company_employee_path(company, employee)

    expect(page).to have_button("Resend invitation email", wait: 10)
    click_button "Resend invitation email"

    expect(page).to have_content(/Invitation email sent/i, wait: 10)

    perform_enqueued_jobs(only: ActionMailer::MailDeliveryJob)
    expect(ActionMailer::Base.deliveries.size).to eq(1)
    expect(ActionMailer::Base.deliveries.last.to).to eq([ employee.reload.user.email ])
  end

  scenario "creates a login later for an employee without one" do
    visit edit_company_employee_path(company, employee_without_login)

    expect(page).to have_content("No login linked", wait: 10)
    click_button "Create login"

    expect(page).to have_selector('input[name="email"]', wait: 10)
    fill_in "email", with: "created.later@example.com"
    click_button "Send invitation"

    expect(page).to have_content("created.later@example.com", wait: 10)
    expect(employee_without_login.reload.user.email).to eq("created.later@example.com")

    perform_enqueued_jobs(only: ActionMailer::MailDeliveryJob)
    expect(ActionMailer::Base.deliveries.size).to eq(1)
    expect(ActionMailer::Base.deliveries.last.to).to eq([ "created.later@example.com" ])
  end
end
