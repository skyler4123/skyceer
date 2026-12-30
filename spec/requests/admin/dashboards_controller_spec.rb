# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Admin::Dashboards", type: :request do
  let(:admin) { create(:user, :admin) }
  let(:company_owner_user) { create(:user, :company_owner) }
  let(:json_headers) { { "ACCEPT" => "application/json" } }

  around do |example|
    original = ActionController::Base.allow_forgery_protection
    ActionController::Base.allow_forgery_protection = false
    example.run
    ActionController::Base.allow_forgery_protection = original
  end

  describe "GET /admin/dashboard" do
    context "when signed in as admin" do
      before { get sign_in_for_test_path(email: admin.email) }

      it "returns the JSON dashboard payload" do
        get "/admin/dashboard", headers: json_headers

        expect(response).to have_http_status(:ok)
        body = JSON.parse(response.body)
        expect(body["owners"]).to include("used", "limit", "remaining", "status", "new_last_30_days")
        expect(body["owners"]["limit"]).to eq(MAX_COMPANY_OWNERS)
        expect(body["companies"]).to include("total", "new_last_30_days")
        expect(body["users"]["by_role"]).to include("company_owner", "company_employee", "company_customer", "platform_staff")
        expect(body["totals"].keys).to contain_exactly(
          "branches", "departments", "employees", "customers", "suppliers",
          "products", "services", "orders", "invoices"
        )
        expect(body["waiting"]).to include(
          "open_tickets", "unassigned_tickets", "urgent_tickets",
          "unreviewed_ai_conversations", "companies_zero_credits"
        )
      end

      it "returns the HTML shell" do
        get "/admin/dashboard"

        expect(response).to have_http_status(:ok)
      end

      it "fails the request for a non-admin (redirects to root)" do
        get sign_in_for_test_path(email: company_owner_user.email)
        get "/admin/dashboard", headers: json_headers

        expect(response).to redirect_to(root_path)
      end
    end

    context "when not signed in" do
      it "redirects" do
        get "/admin/dashboard"

        expect(response).to have_http_status(:redirect)
      end
    end
  end
end
