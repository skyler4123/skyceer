# frozen_string_literal: true

require "rails_helper"

RSpec.feature "Mobile admin tickets", type: :feature, js: true do
  let(:company) { create(:company) }
  let(:owner) { company.employees.find_by(business_type: "owner") }
  let(:admin) { create(:user, :admin) }
  let!(:ticket) { CompanyTicket.create!(company: company, employee: owner, name: "VPN broken") }

  before { sign_in(admin) }

  scenario "shows the cross-company pool and filters unassigned tickets" do
    ticket.assign_to!(admin, actor: admin)
    other_company = create(:company)
    CompanyTicket.create!(
      company: other_company,
      employee: other_company.employees.find_by(business_type: "owner"),
      name: "Billing issue"
    )

    visit mobile_admin_tickets_path

    expect(page).to have_content("Support tickets", wait: 10)
    expect(page).to have_content("VPN broken")
    expect(page).to have_content("Billing issue")
    expect(page).to have_content("Unassigned only")

    click_button "Unassigned only"

    expect(page).to have_content("Billing issue", wait: 10)
    expect(page).not_to have_content("VPN broken")
  end

  scenario "opens a ticket from the list" do
    visit mobile_admin_tickets_path
    expect(page).to have_link("VPN broken", href: mobile_admin_ticket_path(ticket), wait: 10)
  end
end
