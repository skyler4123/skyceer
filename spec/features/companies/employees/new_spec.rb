# frozen_string_literal: true

require "rails_helper"

RSpec.feature "Companies::Employees New", type: :feature, js: true, active_job: true do
  include ActiveJob::TestHelper

  let(:company) { create(:company) }
  let(:owner) { company.user }
  let(:owner_employee) { company.employees.find_by!(business_type: :owner) }
  let(:branch) { create(:branch, company: company) }
  let!(:role) { create(:role, company: company, name: "Shift Lead") }

  before do
    ActionMailer::Base.deliveries.clear
    sign_in(owner)
    seed_client_cache
  end

  def seed_client_cache
    page.execute_script("localStorage.clear()")

    company_data = JSON.parse(company.reload.to_json).merge(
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
      employees: []
    }

    page.execute_script("localStorage.setItem('client_cache_data', arguments[0])", payload.to_json)
    page.execute_script("localStorage.setItem('client_cache_version', 'forced')")
    page.execute_script("document.cookie = 'client_cache_version=forced; path=/'")
  end

  scenario "owner creates an employee without a login" do
    visit new_company_employee_path(company)

    expect(page).to have_selector('input[name="employee[name]"]', wait: 10)

    fill_in "employee[name]", with: "No Login Person"
    fill_in "employee[email]", with: "nologin@example.com"

    click_button "Save Employee"

    expect(page).to have_content("No Login Person", wait: 10)
    employee = Employee.find_by!(name: "No Login Person")
    expect(employee.user).to be_nil
    expect(employee.email).to eq("nologin@example.com")

    perform_enqueued_jobs(only: ActionMailer::MailDeliveryJob)
    expect(ActionMailer::Base.deliveries).to be_empty
  end

  scenario "owner creates an employee with a role and a login, then the user sets a password and signs in" do
    visit new_company_employee_path(company)

    expect(page).to have_selector('input[name="employee[name]"]', wait: 10)

    fill_in "employee[name]", with: "Login Person"
    fill_in "employee[email]", with: "login.person@example.com"
    select "Shift Lead", from: "employee[role_id]"
    check "Create a login for this employee"

    click_button "Save Employee"

    expect(page).to have_content("Login Person", wait: 10)
    employee = Employee.find_by!(name: "Login Person")
    expect(employee.user.email).to eq("login.person@example.com")
    expect(employee.roles).to include(role)

    perform_enqueued_jobs(only: ActionMailer::MailDeliveryJob)
    expect(ActionMailer::Base.deliveries.size).to eq(1)
    mail = ActionMailer::Base.deliveries.last
    expect(mail.to).to eq([ "login.person@example.com" ])

    sid = CGI.unescape(mail.body.encoded[/sid=([^"<\s]+)/, 1])
    expect(sid).to be_present

    # The owner created the account in this browser; the invitee opens the
    # link on their own device, so clear the owner session first.
    visit sign_out_path
    visit edit_identity_password_reset_path(sid: sid)
    fill_in "New password", with: "Welcome@1234"
    fill_in "Confirm new password", with: "Welcome@1234"
    click_button "Save changes"

    expect(page).to have_current_path(sign_in_path, wait: 10)

    ConsentRecord.record_signup_acceptances!(employee.reload.user, locale: "en", source: "spec")

    visit sign_in_path
    within "form[role='sign-in-form']", wait: 10 do
      find("input[name='email']", wait: 5).set("login.person@example.com")
      find("input[name='password']", wait: 5).set("Welcome@1234")
      click_button "Sign In"
    end

    expect(page).to have_selector("[data-controller='avatar']", wait: 10)

    visit companies_redirect_index_path
    expect(page).to have_current_path(company_dashboards_path(employee.reload.company), wait: 10)
  end

  scenario "rejects an email that belongs to another owner and keeps the form values" do
    other_owner = create(:user, :company_owner)
    Seed::UserService.create(
      email: "taken@example.com",
      parent_user: other_owner,
      system_role: :company_employee
    )

    visit new_company_employee_path(company)
    expect(page).to have_selector('input[name="employee[name]"]', wait: 10)

    fill_in "employee[name]", with: "Rejected Person"
    fill_in "employee[email]", with: "taken@example.com"
    check "Create a login for this employee"

    click_button "Save Employee"

    expect(page).to have_content(/another owner's account/i, wait: 10)
    expect(Employee.find_by(name: "Rejected Person")).to be_nil
    expect(find("input[name='employee[name]']").value).to eq("Rejected Person")
  end

  scenario "rejects an unowned self-signup email and keeps the form values" do
    Seed::UserService.create(
      email: "unowned@example.com",
      system_role: :company_employee
    )

    visit new_company_employee_path(company)
    expect(page).to have_selector('input[name="employee[name]"]', wait: 10)

    fill_in "employee[name]", with: "Unowned Person"
    fill_in "employee[email]", with: "unowned@example.com"
    check "Create a login for this employee"

    click_button "Save Employee"

    expect(page).to have_content(/not managed by this owner/i, wait: 10)
    expect(Employee.find_by(name: "Unowned Person")).to be_nil
    expect(find("input[name='employee[name]']").value).to eq("Unowned Person")
  end

  scenario "marks the email as required when the login checkbox is checked" do
    visit new_company_employee_path(company)
    expect(page).to have_selector('input[name="employee[email]"]', wait: 10)

    check "Create a login for this employee"

    expect(find("input[name='employee[email]']")[:required]).to be_truthy
  end

  scenario "rejects a duplicate employee email in the same company" do
    Employee.create!(
      company: company,
      name: "Existing Email",
      business_type: :full_time,
      email: "duplicate@example.com"
    )

    visit new_company_employee_path(company)
    expect(page).to have_selector('input[name="employee[name]"]', wait: 10)

    fill_in "employee[name]", with: "Duplicate Person"
    fill_in "employee[email]", with: "duplicate@example.com"

    click_button "Save Employee"

    expect(page).to have_content(/has already been taken/i, wait: 10)
    expect(Employee.find_by(name: "Duplicate Person")).to be_nil
  end

  scenario "rejects an invitation link after the 15-minute window" do
    employee = Employee.create!(
      company: company,
      name: "Expired Invite",
      business_type: :full_time,
      email: "expired.invite@example.com"
    )
    Employees::CreateLoginService.new(employee: employee, actor_employee: owner_employee).call
    perform_enqueued_jobs(only: ActionMailer::MailDeliveryJob)

    mail = ActionMailer::Base.deliveries.last
    sid = CGI.unescape(mail.body.encoded[/sid=([^"<\s]+)/, 1])
    expect(sid).to be_present

    travel_to 15.minutes.from_now + 1.second do
      visit edit_identity_password_reset_path(sid: sid)

      expect(page).to have_current_path(new_identity_password_reset_path, wait: 10)
      expect(page).to have_selector("p#alert", text: "That password reset link is invalid", wait: 10)
    end
  end
end
