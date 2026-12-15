# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Mobile admin sign-in", type: :request do
  let(:admin) { create(:user, :admin) }
  let(:employee) { create(:user) }

  around do |example|
    original = ActionController::Base.allow_forgery_protection
    ActionController::Base.allow_forgery_protection = false
    example.run
    ActionController::Base.allow_forgery_protection = original
  end

  it "renders only the staff shell" do
    get mobile_admin_sign_in_path

    expect(response).to have_http_status(:ok)
    expect(response.body).to include('data-controller="mobile--admin--sessions--new"')
    expect(response.body).to include(
      %(data-json-url="#{mobile_admin_sign_in_path(format: :json)}")
    )
    expect(response.body).not_to include("Sign in to the support console")
  end

  it "returns the empty sign-in payload as JSON" do
    get mobile_admin_sign_in_path(format: :json)

    expect(response).to have_http_status(:ok)
    expect(JSON.parse(response.body)["email"]).to be_nil
  end

  it "redirects a valid staff sign-in to the admin home" do
    post mobile_admin_sign_in_path, params: { email: admin.email, password: "Password@1234" }

    expect(response).to redirect_to(mobile_admin_home_path)
  end

  it "rejects a valid employee account with 422" do
    post mobile_admin_sign_in_path, params: { email: employee.email, password: "Password@1234" }

    expect(response).to have_http_status(:unprocessable_content)
    expect(response.body).to include('data-controller="mobile--admin--sessions--new"')
    expect(response.body).to include("This account does not have platform staff access.")
    expect(response.body).to include(employee.email)
  end

  it "rejects invalid credentials with 422 and keeps the email" do
    post mobile_admin_sign_in_path, params: { email: admin.email, password: "wrong_password" }

    expect(response).to have_http_status(:unprocessable_content)
    expect(response.body).to include("Invalid email or password")
    expect(response.body).to include(admin.email)
  end

  it "redirects a signed-in staff user away from the sign-in page" do
    get sign_in_for_test_path(email: admin.email)
    get mobile_admin_sign_in_path

    expect(response).to redirect_to(mobile_admin_home_path)
  end

  it "still renders the form for a signed-in non-staff user" do
    get sign_in_for_test_path(email: employee.email)
    get mobile_admin_sign_in_path

    expect(response).to have_http_status(:ok)
    expect(response.body).to include("mobile--admin--sessions--new")
  end
end
