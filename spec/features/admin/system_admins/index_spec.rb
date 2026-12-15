require "rails_helper"

RSpec.feature "Admin::SystemAdmins", type: :feature, js: true, active_job: true do
  include ActiveJob::TestHelper
  before do
    stub_const("SYSTEM_SUPER_ADMIN_EMAILS", %w[boss@example.com missing@example.com conflict@example.com system_vn@system.com])
    stub_const("SYSTEM_ADMIN_EMAILS", %w[crew@example.com])
  end

  def create_user(email:, role:)
    User.create!(
      email: email, system_role: role, verified: true,
      password: "Password@12345", password_confirmation: "Password@12345",
      name: "Fake #{email}"
    )
  end

  let!(:boss) { create_user(email: "boss@example.com", role: :super_admin) }
  let!(:crew) { create_user(email: "crew@example.com", role: :admin) }
  let!(:system_user) { create_user(email: "system_vn@system.com", role: :super_admin) }
  # Conflict row: validation refuses creating a non-staff account with a
  # listed email, so create it under a placeholder and flip the email.
  let!(:conflict_user) do
    create_user(email: "placeholder@example.com", role: :company_owner)
      .tap { |user| user.update_columns(email: "conflict@example.com") }
  end
  let!(:former_staff) do
    create_user(email: "former@example.com", role: :company_employee)
      .tap { |user| user.update_columns(system_role: User.system_roles[:admin]) }
  end
  let!(:outsider) { create_user(email: "outsider@example.com", role: :company_employee) }

  scenario "admin sees the sidebar item, every status, and can filter" do
    sign_in(crew)
    visit admin_system_admins_path

    expect(page).to have_link("System Admins", href: admin_system_admins_path, wait: 10)
    expect(page).to have_content("boss@example.com")
    expect(page).to have_content("missing@example.com")
    expect(page).to have_content("Not provisioned yet")
    expect(page).to have_content("conflict@example.com")
    expect(page).to have_content("Account conflict")
    expect(page).to have_content("former@example.com")
    expect(page).to have_content("Not authorized")
    expect(page).to have_content("No account yet")
    expect(page).to have_button("Resend invitation email", disabled: true)

    click_button "Not provisioned yet"

    expect(page).to have_content("missing@example.com", wait: 10)
    expect(page).not_to have_content("boss@example.com")

    click_button "All"

    expect(page).to have_content("boss@example.com", wait: 10)
  end

  scenario "admin resends the invitation email for a provisioned account" do
    sign_in(crew)
    visit admin_system_admins_path

    expect(page).to have_content("boss@example.com", wait: 10)
    all(:button, "Resend invitation email", disabled: false).first.click

    expect(page).to have_content(/Invitation email sent/i, wait: 10)

    perform_enqueued_jobs(only: ActionMailer::MailDeliveryJob)
    expect(ActionMailer::Base.deliveries.size).to eq(1)
    expect(ActionMailer::Base.deliveries.last.to).to eq([ "boss@example.com" ])
  end

  scenario "non-admin user is redirected to root" do
    sign_in(outsider)

    visit admin_system_admins_path

    expect(page).to have_current_path(root_path, wait: 10)
  end
end
