# frozen_string_literal: true

require "rails_helper"

RSpec.feature "Mobile admin ticket live updates", type: :feature, js: true do
  let!(:system_record) { System.find_or_create_by!(code: "system_mobile_admin_ticket_ws_spec") { |s| s.name = "Spec System" } }
  let(:company) { create(:company) }
  let(:owner) { company.employees.find_by(business_type: "owner") }
  let(:admin) { create(:user, :admin) }
  let!(:ticket) { CompanyTicket.create!(company: company, employee: owner, name: "VPN broken") }

  before { sign_in(admin) }

  scenario "a comment broadcast refreshes the detail without clicking Refresh" do
    visit mobile_admin_ticket_path(ticket)
    expect(page).to have_content("VPN broken", wait: 10)

    expect(page.evaluate_script("!!window.WEBSOCKET")).to be(true)
    expect(page.evaluate_script("Object.keys(window.WEBSOCKET.listeners).length")).to be >= 1

    message = "Live reply #{SecureRandom.hex(4)}"
    page.execute_script(
      "fetchJson(Helpers.comment_admin_company_ticket_path(arguments[0]), " \
      "{ method: 'POST', body: { company_ticket_comment: { message: arguments[1] } } })",
      ticket.id.to_s, message
    )

    expect(page).to have_content(message, wait: 15)
  end
end
