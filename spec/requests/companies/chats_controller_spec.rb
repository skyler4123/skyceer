# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Companies::ChatsController", type: :request do
  let(:company) { create(:company) }
  let(:owner) { company.user }
  let(:json_headers) { { "ACCEPT" => "application/json", "Content-Type" => "application/json" } }

  around do |example|
    original = ActionController::Base.allow_forgery_protection
    ActionController::Base.allow_forgery_protection = false
    example.run
  ensure
    ActionController::Base.allow_forgery_protection = original
  end

  def create_store
    AiChatStore.create!(
      provider: "gemini",
      remote_id: "fileSearchStores/test-store",
      display_name: AI_CHAT_STORE_DISPLAY_NAME,
      status: "ready",
      corpus_version: Ai::Chat::CorpusManifest.version
    )
  end

  describe "GET /companies/:company_id/chat" do
    it "redirects an unauthenticated visitor" do
      get company_chat_path(company)

      expect(response).to have_http_status(:redirect)
    end

    it "redirects an employee from another company" do
      other_company = create(:company)
      get sign_in_for_test_path(email: other_company.user.email)

      get company_chat_path(company)

      expect(response).to have_http_status(:redirect)
    end

    it "renders the shell for an employee" do
      get sign_in_for_test_path(email: owner.email)

      get company_chat_path(company), headers: { "Accept" => "text/html" }

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("companies--chats--show")
    end

    it "stays available while the company is suspended" do
      company.update_columns(workflow_status: Company.workflow_statuses[:suspend])
      Rails.ram_cache.delete(CacheKeyService.company_suspended(company.id))
      Rails.sync_cache.delete(CacheKeyService.company(company.id))
      get sign_in_for_test_path(email: owner.email)

      get company_chat_path(company), headers: { "Accept" => "text/html" }

      expect(response).to have_http_status(:ok)
    end
  end

  describe "POST /companies/:company_id/chat/session" do
    before do
      stub_const("GEMINI_API_KEY", "test-gemini-key")
      create_store
      get sign_in_for_test_path(email: owner.email)
    end

    it "returns the stream URL, session id, token, and expiry" do
      post session_company_chat_path(company),
        params: { tab_id: "tab-1" }.to_json,
        headers: json_headers

      expect(response).to have_http_status(:ok)
      body = JSON.parse(response.body)
      expect(body).to include(
        "stream_url" => AI_CHAT_STREAM_URL,
        "session_id" => be_a(String),
        "token" => be_a(String),
        "expires_at" => be_a(String)
      )

      claims = JWT.decode(body["token"], AI_STREAM_JWT_SECRET, true, algorithm: "HS256").first
      expect(claims["session_id"]).to eq(body["session_id"])
      expect(claims["tab_id"]).to eq("tab-1")
      expect(claims["aud"]).to eq("ai-stream")
      expect(claims["company_id"]).to eq(company.id)
    end

    it "returns 422 when the tab id is blank" do
      post session_company_chat_path(company),
        params: { tab_id: "" }.to_json,
        headers: json_headers

      expect(response).to have_http_status(:unprocessable_content)
      expect(JSON.parse(response.body)["errors"]).to be_present
    end

    it "returns a generic 503 when the assistant is not configured and never leaks the key" do
      stub_const("GEMINI_API_KEY", nil)

      post session_company_chat_path(company),
        params: { tab_id: "tab-1" }.to_json,
        headers: json_headers

      expect(response).to have_http_status(:service_unavailable)
      body = response.body
      expect(JSON.parse(body)["errors"]).to contain_exactly("The assistant is not available right now.")
      expect(body).not_to include("test-gemini-key")
    end
  end
end
