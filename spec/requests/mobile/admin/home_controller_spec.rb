# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Mobile admin home", type: :request do
  let(:company) { create(:company) }
  let(:owner) { company.employees.find_by(business_type: "owner") }
  let(:admin) { create(:user, :admin) }
  let!(:ticket) do
    CompanyTicket.create!(company: company, employee: owner, name: "VPN broken", priority: :urgent)
  end

  it "renders only the shell with staff socket channels" do
    get sign_in_for_test_path(email: admin.email)
    get mobile_admin_home_path

    expect(response).to have_http_status(:ok)
    expect(response.body).to include('data-controller="mobile--admin--home--index"')
    expect(response.body).to include(
      %(data-json-url="#{mobile_admin_home_path(format: :json)}")
    )
    expect(response.body).to include("data-websocket-token-value")
    expect(response.body).not_to include("client-cache")
    expect(response.body).not_to include("Recent tickets")
  end

  it "returns real counts and recent tickets" do
    get sign_in_for_test_path(email: admin.email)
    get mobile_admin_home_path(format: :json)

    expect(response).to have_http_status(:ok)
    json = JSON.parse(response.body)
    expect(json.dig("admin", "name")).to be_present
    expect(json.dig("admin", "system_role")).to eq("admin")
    expect(json.dig("counts", "open")).to eq(1)
    expect(json.dig("counts", "unassigned")).to eq(1)
    expect(json.dig("counts", "urgent")).to eq(1)
    expect(json.dig("counts", "companies")).to eq(Company.count)
    expect(json["recent_tickets"].size).to eq(1)
    expect(json["recent_tickets"].first).to include(
      "id" => ticket.id,
      "name" => "VPN broken",
      "company_name" => company.name,
      "employee_name" => owner.name,
      "status" => "open",
      "priority" => "urgent"
    )
  end

  it "excludes resolved tickets from the open counts" do
    ticket.transition_to!("resolved", actor: admin)

    get sign_in_for_test_path(email: admin.email)
    get mobile_admin_home_path(format: :json)

    json = JSON.parse(response.body)
    expect(json.dig("counts", "open")).to eq(0)
    expect(json.dig("counts", "unassigned")).to eq(0)
    expect(json.dig("counts", "urgent")).to eq(0)
    expect(json["recent_tickets"].first["status"]).to eq("resolved")
  end

  it "blocks non-staff users with 404" do
    get sign_in_for_test_path(email: create(:user).email)
    get mobile_admin_home_path

    expect(response).to have_http_status(:not_found)
  end

  it "redirects signed-out visitors to the staff sign-in" do
    get mobile_admin_home_path

    expect(response).to redirect_to(mobile_admin_sign_in_path)
  end
end
