# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Admin::SystemAdmins", type: :request do
  before do
    stub_const("SYSTEM_SUPER_ADMIN_EMAILS", %w[boss@example.com missing@example.com conflict@example.com system_vn@system.com])
    stub_const("SYSTEM_ADMIN_EMAILS", %w[crew@example.com])
  end

  around do |example|
    original = ActionController::Base.allow_forgery_protection
    ActionController::Base.allow_forgery_protection = false
    example.run
  ensure
    ActionController::Base.allow_forgery_protection = original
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

  describe "GET /admin/system_admins" do
    before { get sign_in_for_test_path(email: crew.email) }

    it "lists every allowlisted email and off-list staff row with counts" do
      get "/admin/system_admins", headers: { "ACCEPT" => "application/json" }

      expect(response).to have_http_status(:ok)
      body = JSON.parse(response.body)
      rows = body["system_admins"].index_by { |row| row["email"] }
      expect(rows["boss@example.com"]["status"]).to eq("active")
      expect(rows["boss@example.com"]["resend_available"]).to be(true)
      expect(rows["missing@example.com"]["status"]).to eq("not_provisioned")
      expect(rows["conflict@example.com"]["status"]).to eq("conflict")
      expect(rows["former@example.com"]["status"]).to eq("not_authorized")
      expect(body["counts"]).to include(
        "total" => 6, "active" => 3, "not_provisioned" => 1,
        "conflict" => 1, "not_authorized" => 1
      )
    end

    it "filters by status" do
      get "/admin/system_admins", params: { status: "conflict" }, headers: { "ACCEPT" => "application/json" }

      emails = JSON.parse(response.body)["system_admins"].map { |row| row["email"] }
      expect(emails).to eq([ "conflict@example.com" ])
    end
  end

  describe "POST resend_invitation" do
    before { get sign_in_for_test_path(email: crew.email) }

    it "enqueues the invitation mail for a provisioned staff account", :active_job do
      expect {
        post "/admin/system_admins/#{boss.id}/resend_invitation", headers: { "ACCEPT" => "application/json" }
      }.to have_enqueued_mail(UserMailer, :invitation_instructions)

      expect(response).to have_http_status(:ok)
      expect(JSON.parse(response.body)["message"]).to eq("Invitation email sent to boss@example.com.")
    end

    it "rejects a conflict account with no mail sent", :active_job do
      expect {
        post "/admin/system_admins/#{conflict_user.id}/resend_invitation", headers: { "ACCEPT" => "application/json" }
      }.not_to have_enqueued_mail(UserMailer, :invitation_instructions)

      expect(response).to have_http_status(:unprocessable_content)
      expect(JSON.parse(response.body)["errors"]).to be_present
    end

    it "rejects an off-list staff account with no mail sent", :active_job do
      expect {
        post "/admin/system_admins/#{former_staff.id}/resend_invitation", headers: { "ACCEPT" => "application/json" }
      }.not_to have_enqueued_mail(UserMailer, :invitation_instructions)

      expect(response).to have_http_status(:unprocessable_content)
      expect(JSON.parse(response.body)["errors"]).to be_present
    end

    it "rejects a @system.com system account with no mail sent", :active_job do
      expect {
        post "/admin/system_admins/#{system_user.id}/resend_invitation", headers: { "ACCEPT" => "application/json" }
      }.not_to have_enqueued_mail(UserMailer, :invitation_instructions)

      expect(response).to have_http_status(:unprocessable_content)
      expect(JSON.parse(response.body)["errors"]).to be_present
    end

    it "404s for an unknown user id" do
      post "/admin/system_admins/#{SecureRandom.uuid}/resend_invitation", headers: { "ACCEPT" => "application/json" }

      expect(response).to have_http_status(:not_found)
    end
  end

  describe "access gate" do
    it "redirects non-admin users to root" do
      get sign_in_for_test_path(email: conflict_user.email)

      get "/admin/system_admins"

      expect(response).to redirect_to(root_path)
    end
  end
end
