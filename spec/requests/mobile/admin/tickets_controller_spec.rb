# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Mobile admin tickets", type: :request do
  let(:company) { create(:company) }
  let(:owner) { company.employees.find_by(business_type: "owner") }
  let(:admin) { create(:user, :admin) }
  let!(:ticket) { CompanyTicket.create!(company: company, employee: owner, name: "VPN broken") }

  it "renders only the shell hydrated from the admin ticket API" do
    get sign_in_for_test_path(email: admin.email)
    get mobile_admin_tickets_path

    expect(response).to have_http_status(:ok)
    expect(response.body).to include('data-controller="mobile--admin--tickets--index"')
    expect(response.body).to include(
      %(data-json-url="#{admin_company_tickets_path(format: :json)}")
    )
    expect(response.body).not_to include("VPN broken")
  end

  it "renders the detail shell with the ticket company socket channel" do
    get sign_in_for_test_path(email: admin.email)
    get mobile_admin_ticket_path(ticket)

    expect(response).to have_http_status(:ok)
    expect(response.body).to include('data-controller="mobile--admin--tickets--show"')
    expect(response.body).to include(
      %(data-json-url="#{admin_company_ticket_path(ticket, format: :json)}")
    )
    expect(response.body).to include("data-websocket-token-value")
  end

  it "keeps the shell 200 for a missing ticket so the native shell does not sign out" do
    get sign_in_for_test_path(email: admin.email)
    get mobile_admin_ticket_path("00000000-0000-0000-0000-000000000000")

    expect(response).to have_http_status(:ok)
    expect(response.body).to include("mobile--admin--tickets--show")
  end

  it "blocks non-staff users from a ticket detail with 404" do
    get sign_in_for_test_path(email: create(:user).email)
    get mobile_admin_ticket_path(ticket)

    expect(response).to have_http_status(:not_found)
  end

  it "blocks non-staff users with 404" do
    get sign_in_for_test_path(email: create(:user).email)
    get mobile_admin_tickets_path

    expect(response).to have_http_status(:not_found)
  end

  it "redirects signed-out visitors to the staff sign-in" do
    get mobile_admin_tickets_path

    expect(response).to redirect_to(mobile_admin_sign_in_path)
  end
end
