# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Companies::Chats", type: :request do
  let(:company) { create(:company) }
  let(:owner_user) { company.user }

  around do |example|
    original = ActionController::Base.allow_forgery_protection
    ActionController::Base.allow_forgery_protection = false
    example.run
    ActionController::Base.allow_forgery_protection = original
  end

  describe "GET /companies/:id/chat" do
    context "when authenticated as an employee" do
      before { get sign_in_for_test_path(email: owner_user.email) }

      it "returns the HTML shell" do
        get company_chat_path(company)

        expect(response).to have_http_status(:ok)
      end
    end

    context "when not signed in" do
      it "redirects away" do
        get company_chat_path(company)

        expect(response).to have_http_status(:redirect)
      end
    end

    context "when signed in without an employee record in the company" do
      let(:outsider) { create(:user) }

      before { get sign_in_for_test_path(email: outsider.email) }

      it "does not open the page" do
        get company_chat_path(company)

        expect(response).to have_http_status(:redirect)
      end
    end
  end

  describe "POST /companies/:id/chat/token" do
    context "when authenticated as an employee" do
      before { get sign_in_for_test_path(email: owner_user.email) }

      it "returns only the stream URL, token, and expiry" do
        post company_chat_token_path(company), headers: { "Accept" => "application/json" }

        expect(response).to have_http_status(:ok)
        expect(response.parsed_body.keys).to contain_exactly("stream_url", "token", "expires_at")
        expect(response.headers["Cache-Control"]).to include("no-store")
      end

      it "issues a token that verifies for this employee and company" do
        post company_chat_token_path(company), headers: { "Accept" => "application/json" }

        claims = Ai::Chat::Token.verify(response.parsed_body["token"])
        employee = company.employees.find_by(user: owner_user)

        expect(claims).to include(
          "sub" => owner_user.id,
          "emp" => employee.id,
          "cid" => company.id
        )
      end
    end

    context "when the company is suspended" do
      let(:company) { create(:company) }

      before do
        company.update!(workflow_status: :suspend)
        get sign_in_for_test_path(email: owner_user.email)
      end

      it "blocks the token" do
        post company_chat_token_path(company), headers: { "Accept" => "application/json" }

        expect(response).to have_http_status(:forbidden)
      end
    end
  end
end
