# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Mobile admin profile", type: :request do
  let(:admin) { create(:user, :admin) }

  it "renders only the shell" do
    get sign_in_for_test_path(email: admin.email)
    get mobile_admin_profile_path

    expect(response).to have_http_status(:ok)
    expect(response.body).to include('data-controller="mobile--admin--profiles--show"')
    expect(response.body).to include(
      %(data-json-url="#{mobile_admin_profile_path(format: :json)}")
    )
    expect(response.body).not_to include(admin.email)
  end

  it "returns the signed-in staff account" do
    get sign_in_for_test_path(email: admin.email)
    get mobile_admin_profile_path(format: :json)

    expect(response).to have_http_status(:ok)
    json = JSON.parse(response.body)
    expect(json.dig("admin", "name")).to be_present
    expect(json.dig("admin", "email")).to eq(admin.email)
    expect(json.dig("admin", "system_role")).to eq("admin")
    expect(json["admin"].keys).not_to include("username", "phone_number")
  end

  it "blocks non-staff users with 404" do
    get sign_in_for_test_path(email: create(:user).email)
    get mobile_admin_profile_path

    expect(response).to have_http_status(:not_found)
  end

  it "redirects signed-out visitors to the staff sign-in" do
    get mobile_admin_profile_path

    expect(response).to redirect_to(mobile_admin_sign_in_path)
  end
end
