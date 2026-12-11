# frozen_string_literal: true

require "rails_helper"

RSpec.feature "Mobile admin tickets", type: :feature, js: true do
  let!(:system_record) { System.find_or_create_by!(code: "system_mobile_admin_ticket_spec") { |s| s.name = "Spec System" } }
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

  scenario "replies as support, picks up, and resolves the ticket" do
    visit mobile_admin_ticket_path(ticket)

    expect(page).to have_content("VPN broken", wait: 10)
    expect(page).to have_content(company.name)

    click_button "Pick Up"
    expect(page).to have_content(admin.name, wait: 10)

    fill_in "company_ticket_comment[message]", with: "Fixed in v2"
    click_button "Post Reply"
    expect(page).to have_content("Fixed in v2", wait: 10)
    expect(page).to have_content("Skyceer Support")

    click_button "Resolve"
    expect(page).to have_content("Resolved", wait: 10)
  end

  scenario "rejects an unsupported attachment before posting" do
    visit mobile_admin_ticket_path(ticket)
    expect(page).to have_content("VPN broken", wait: 10)

    note = Tempfile.new([ "note", ".txt" ]).tap { |file| file.write("not allowed"); file.rewind }
    fill_in "company_ticket_comment[message]", with: "See attached"
    attach_file "company_ticket_comment[file_attachments][]", note.path

    click_button "Post Reply"

    expect(page).to have_content("Only PNG/JPEG images or Excel files are allowed", wait: 10)
    expect(ticket.ticket_comments.count).to eq(0)
  end

  scenario "clears the reply box after posting" do
    visit mobile_admin_ticket_path(ticket)
    expect(page).to have_content("VPN broken", wait: 10)

    fill_in "company_ticket_comment[message]", with: "Done here"
    click_button "Post Reply"

    expect(page).to have_content("Done here", wait: 10)
    expect(page).to have_field("company_ticket_comment[message]", with: "")
  end

  scenario "keeps the reply draft when the detail refreshes" do
    visit mobile_admin_ticket_path(ticket)
    expect(page).to have_content("VPN broken", wait: 10)

    fill_in "company_ticket_comment[message]", with: "Draft reply"
    click_button "Refresh"

    expect(page).to have_field("company_ticket_comment[message]", with: "Draft reply", wait: 10)
  end

  scenario "shows readable activity entries" do
    ticket.transition_to!("resolved", actor: admin)

    visit mobile_admin_ticket_path(ticket)
    expect(page).to have_content("VPN broken", wait: 10)

    find("details summary").click

    expect(page).to have_content("Status changed", wait: 10)
    expect(page).to have_content(admin.name, wait: 10)
    expect(page).to have_content("Skyceer Support", wait: 10)
    expect(page).not_to have_content("status_changed")
  end

  scenario "keeps the activity block open across a refresh" do
    visit mobile_admin_ticket_path(ticket)
    expect(page).to have_content("VPN broken", wait: 10)

    find("details summary").click
    click_button "Refresh"

    expect(page).to have_selector("details[data-ticket-activity][open]", wait: 10)
  end
end
