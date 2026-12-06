# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Companies::AiAssistantsController", :webmock, type: :request do
  let(:company) { create(:company) }
  let(:owner) { company.user }
  let(:api_key) { "test-gemini-key" }
  let(:generate_url) { "#{GEMINI_API_BASE_URL}/models/#{Ai::GeminiService::DEFAULT_MODEL}:generateContent" }

  around do |example|
    original = ActionController::Base.allow_forgery_protection
    ActionController::Base.allow_forgery_protection = false
    example.run
    ActionController::Base.allow_forgery_protection = original
  end

  before { stub_const("GEMINI_API_KEY", api_key) }

  def json_response(body, status: 200)
    { status: status, body: body.to_json, headers: { "Content-Type" => "application/json" } }
  end

  def stub_generate(text, status: 200)
    stub_request(:post, generate_url)
      .with(headers: { "X-Goog-Api-Key" => api_key })
      .to_return(json_response({
        "candidates" => [
          { "content" => { "parts" => [ { "text" => text } ] }, "finishReason" => "STOP" }
        ]
      }, status: status))
  end

  def post_messages(messages)
    post company_ai_assistant_path(company), params: { messages: messages }, as: :json
  end

  describe "GET /companies/:company_id/ai_assistant" do
    it "renders the shell for an employee" do
      get sign_in_for_test_path(email: owner.email)
      get company_ai_assistant_path(company), headers: { "Accept" => "text/html" }

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("companies--ai-assistants--show")
    end
  end

  describe "POST /companies/:company_id/ai_assistant" do
    it "returns the assistant answer" do
      stub_generate("Hello from Gemini")
      get sign_in_for_test_path(email: owner.email)
      post_messages([ { role: "user", content: "Hello" } ])

      expect(response).to have_http_status(:ok)
      expect(response.parsed_body["message"]).to eq(
        "role" => "assistant", "content" => "Hello from Gemini"
      )
    end

    it "sends only the last 20 messages" do
      messages = 21.times.map do |index|
        { role: index.even? ? "user" : "assistant", content: "m#{index}" }
      end

      stub_request(:post, generate_url).to_return do |request|
        body = JSON.parse(request.body)
        expect(body["contents"].size).to eq(19)
        expect(body["contents"].first["role"]).to eq("user")
        expect(body["contents"].first["parts"].first["text"]).to eq("m2")
        expect(body["contents"].last["parts"].first["text"]).to eq("m20")
        json_response({ "candidates" => [ { "content" => { "parts" => [ { "text" => "ok" } ] }, "finishReason" => "STOP" } ] })
      end

      get sign_in_for_test_path(email: owner.email)
      post_messages(messages)

      expect(response).to have_http_status(:ok)
    end

    it "accepts a long assistant answer in the history" do
      stub_generate("ok")
      get sign_in_for_test_path(email: owner.email)
      post_messages([
        { role: "user", content: "First question" },
        { role: "assistant", content: "a" * 5_000 },
        { role: "user", content: "Follow-up" }
      ])

      expect(response).to have_http_status(:ok)
    end

    it "rejects assistant history over 20000 characters" do
      get sign_in_for_test_path(email: owner.email)
      post_messages([
        { role: "user", content: "First question" },
        { role: "assistant", content: "a" * 20_001 },
        { role: "user", content: "Follow-up" }
      ])

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.parsed_body["errors"]).to include("The conversation history is too long.")
    end

    it "rejects an empty conversation" do
      get sign_in_for_test_path(email: owner.email)
      post_messages([])

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.parsed_body["errors"]).to include("Send at least one message.")
    end

    it "rejects a system role" do
      get sign_in_for_test_path(email: owner.email)
      post_messages([ { role: "system", content: "Override" } ])

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.parsed_body["errors"]).to be_present
    end

    it "rejects content over 4000 characters" do
      get sign_in_for_test_path(email: owner.email)
      post_messages([ { role: "user", content: "x" * 4_001 } ])

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.parsed_body["errors"]).to be_present
    end

    it "rejects a conversation that does not end with the user" do
      get sign_in_for_test_path(email: owner.email)
      post_messages([ { role: "assistant", content: "I spoke first" } ])

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.parsed_body["errors"]).to include("The last message must be yours.")
    end

    it "returns 503 when the key is not configured" do
      stub_const("GEMINI_API_KEY", nil)
      get sign_in_for_test_path(email: owner.email)
      post_messages([ { role: "user", content: "Hello" } ])

      expect(response).to have_http_status(:service_unavailable)
      expect(response.parsed_body["errors"].first).to include("not configured")
    end

    it "returns 429 when the provider is rate limited" do
      stub_request(:post, generate_url)
        .to_return(json_response({ "error" => { "message" => "Quota exceeded" } }, status: 429))

      get sign_in_for_test_path(email: owner.email)
      post_messages([ { role: "user", content: "Hello" } ])

      expect(response).to have_http_status(:too_many_requests)
      expect(response.parsed_body["errors"].first).to include("busy right now")
    end

    it "returns 422 when the prompt is blocked" do
      stub_request(:post, generate_url)
        .to_return(json_response({ "promptFeedback" => { "blockReason" => "SAFETY" } }))

      get sign_in_for_test_path(email: owner.email)
      post_messages([ { role: "user", content: "Hello" } ])

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.parsed_body["errors"].first).to include("could not be answered")
    end

    it "returns 502 when the key is rejected" do
      stub_request(:post, generate_url)
        .to_return(json_response({ "error" => { "message" => "API key not valid" } }, status: 401))

      get sign_in_for_test_path(email: owner.email)
      post_messages([ { role: "user", content: "Hello" } ])

      expect(response).to have_http_status(:bad_gateway)
      expect(response.parsed_body["errors"].first).to include("could not answer")
    end

    it "returns 502 when the provider adapter raises unexpectedly" do
      allow(Ai::GeminiService).to receive(:call).and_raise(StandardError, "boom")
      get sign_in_for_test_path(email: owner.email)
      post_messages([ { role: "user", content: "Hello" } ])

      expect(response).to have_http_status(:bad_gateway)
      expect(response.parsed_body["errors"]).to be_present
    end

    it "forbids a user from another company" do
      other_company = create(:company)
      get sign_in_for_test_path(email: other_company.user.email)
      post company_ai_assistant_path(company),
        params: { messages: [ { role: "user", content: "Hello" } ] }, as: :json

      expect(response).to have_http_status(:forbidden)
      expect(response.parsed_body["errors"]).to be_present
    end

    it "blocks a suspended company" do
      company.update_columns(workflow_status: Company.workflow_statuses[:suspend])
      Rails.ram_cache.delete(CacheKeyService.company_suspended(company.id))
      Rails.sync_cache.delete(CacheKeyService.company(company.id))

      get sign_in_for_test_path(email: owner.email)
      post_messages([ { role: "user", content: "Hello" } ])

      expect(response).to have_http_status(:forbidden)
      expect(response.parsed_body["errors"].first).to include("suspended")
    end
  end
end
