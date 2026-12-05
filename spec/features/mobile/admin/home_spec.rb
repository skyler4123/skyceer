# frozen_string_literal: true

require "rails_helper"

RSpec.feature "Mobile admin home", type: :feature, js: true do
  scenario "staff signs in and lands on the admin home" do
    admin = create(:user, :admin)

    visit mobile_admin_sign_in_path
    fill_in "Email", with: admin.email
    fill_in "Password", with: "Password@1234"
    click_button "Sign In"

    expect(page).to have_current_path(mobile_admin_home_path, wait: 10)
    expect(page).to have_content("System overview", wait: 10)
  end

  scenario "shows real system counts and recent tickets" do
    company = create(:company)
    owner = company.employees.find_by(business_type: "owner")
    ticket = CompanyTicket.create!(company: company, employee: owner, name: "VPN broken", priority: :urgent)
    admin = create(:user, :admin)

    sign_in(admin)
    visit mobile_admin_home_path

    expect(page).to have_content("System overview", wait: 10)
    expect(page).to have_content("Open tickets")
    expect(page).to have_content("VPN broken")
    expect(page).to have_content(company.name)
    expect(page).to have_link("VPN broken", href: mobile_admin_ticket_path(ticket))
  end

  scenario "shows the empty state when there are no tickets" do
    admin = create(:user, :admin)

    sign_in(admin)
    visit mobile_admin_home_path

    expect(page).to have_content("No tickets yet", wait: 10)
    expect(page).to have_content("Support tickets will appear here.")
  end
end
