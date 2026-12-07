# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Admin::AiProviders", :webmock, type: :request do
  let(:admin) { create(:user, :admin) }
  let(:company_owner) { create(:user, :company_owner) }
  let(:api_key) { "test-gemini-key" }
  let(:json_headers) { { "ACCEPT" => "application/json" } }
  let(:models_url) { "#{GEMINI_API_BASE_URL}/models" }

  let(:models_body) do
    {
      "models" => [
        {
          "name" => "models/gemini-4-hydrogen",
          "displayName" => "Gemini 4 Hydrogen",
          "inputTokenLimit" => 1_048_576,
          "outputTokenLimit" => 65_536,
          "supportedGenerationMethods" => %w[generateContent]
        },
        {
          "name" => "models/gemini-embedding-2",
          "displayName" => "Gemini Embedding 2",
          "inputTokenLimit" => 2_048,
          "outputTokenLimit" => 1,
          "supportedGenerationMethods" => %w[embedContent]
        }
      ]
    }
  end

  def json_response(body, status: 200)
    { status: status, body: body.to_json, headers: { "Content-Type" => "application/json" } }
  end

  def stub_models(body = models_body)
    stub_request(:get, models_url)
      .with(
        query: { "pageSize" => "1000" },
        headers: { "X-Goog-Api-Key" => api_key }
      )
      .to_return(json_response(body))
  end

  around do |example|
    original = ActionController::Base.allow_forgery_protection
    ActionController::Base.allow_forgery_protection = false
    example.run
    ActionController::Base.allow_forgery_protection = original
  end

  describe "GET /admin/ai_providers" do
    context "when signed in as admin" do
      before { get sign_in_for_test_path(email: admin.email) }

      it "renders the HTML shell" do
        get "/admin/ai_providers"

        expect(response).to have_http_status(:ok)
        expect(response.body).to include("admin--ai-providers--index")
      end

      it "lists Gemini without exposing the key or calling the provider" do
        stub_const("GEMINI_API_KEY", api_key)
        provider_request = stub_request(:get, models_url).to_return(json_response(models_body))

        get "/admin/ai_providers", headers: json_headers

        expect(response).to have_http_status(:ok)
        body = JSON.parse(response.body)
        provider = body["providers"].find { |entry| entry["key"] == "gemini" }

        expect(provider).to include(
          "label" => "Gemini",
          "configured" => true,
          "default_model" => "gemini-4-hydrogen",
          "base_url" => GEMINI_API_BASE_URL
        )
        expect(provider["key_fingerprint"]).to match(/\A[0-9a-f]{8}\z/)
        expect(response.body).not_to include(api_key)
        expect(provider_request).not_to have_been_made
      end

      it "reports an unconfigured provider" do
        stub_const("GEMINI_API_KEY", nil)

        get "/admin/ai_providers", headers: json_headers

        provider = JSON.parse(response.body)["providers"].find { |entry| entry["key"] == "gemini" }
        expect(provider).to include("configured" => false, "key_fingerprint" => nil)
      end
    end

    context "when signed in as non-admin" do
      before { get sign_in_for_test_path(email: company_owner.email) }

      it "redirects to root" do
        get "/admin/ai_providers"

        expect(response).to have_http_status(:redirect)
        expect(response).to redirect_to(root_path)
      end
    end
  end

  describe "POST /admin/ai_providers/:id/sync_knowledge" do
    include ActiveJob::TestHelper

    around do |example|
      original = ActiveJob::Base.queue_adapter
      ActiveJob::Base.queue_adapter = :test
      example.run
    ensure
      ActiveJob::Base.queue_adapter = original
    end

    before { get sign_in_for_test_path(email: admin.email) }

    it "enqueues the sync job and returns the message" do
      stub_const("GEMINI_API_KEY", api_key)

      expect do
        post "/admin/ai_providers/gemini/sync_knowledge", headers: json_headers
      end.to have_enqueued_job(Ai::Chat::SyncCorpusJob).with("gemini")

      expect(response).to have_http_status(:ok)
      expect(JSON.parse(response.body)["message"]).to eq("Knowledge sync started.")
    end

    it "returns 404 for an unknown provider" do
      post "/admin/ai_providers/unknown/sync_knowledge", headers: json_headers

      expect(response).to have_http_status(:not_found)
    end

    it "returns 422 when the provider key is not configured" do
      stub_const("GEMINI_API_KEY", nil)

      post "/admin/ai_providers/gemini/sync_knowledge", headers: json_headers

      expect(response).to have_http_status(:unprocessable_content)
      expect(JSON.parse(response.body)["errors"]).to be_present
    end
  end

  describe "GET /admin/ai_providers/:id/knowledge_status" do
    before { get sign_in_for_test_path(email: admin.email) }

    it "returns the chatbot status payload" do
      stub_const("GEMINI_API_KEY", api_key)
      AiChatStore.create!(
        provider: "gemini",
        remote_id: "fileSearchStores/test-store",
        display_name: AI_CHAT_STORE_DISPLAY_NAME,
        status: "ready",
        documents_count: 119,
        corpus_version: Ai::Chat::CorpusManifest.version
      )

      get "/admin/ai_providers/gemini/knowledge_status", headers: json_headers

      expect(response).to have_http_status(:ok)
      chatbot = JSON.parse(response.body)["chatbot"]
      expect(chatbot).to include("provider" => "gemini", "configured" => true)
      expect(chatbot["store"]).to include("status" => "ready", "documents_count" => 119)
    end

    it "returns 404 for an unknown provider" do
      get "/admin/ai_providers/unknown/knowledge_status", headers: json_headers

      expect(response).to have_http_status(:not_found)
    end
  end

  describe "POST /admin/ai_providers/:id/check" do
    before { get sign_in_for_test_path(email: admin.email) }

    it "returns the account status when the key is valid" do
      stub_const("GEMINI_API_KEY", api_key)
      stub_models

      post "/admin/ai_providers/gemini/check", headers: json_headers

      expect(response).to have_http_status(:ok)
      provider = JSON.parse(response.body)["provider"]

      expect(provider).to include(
        "key" => "gemini",
        "configured" => true,
        "valid" => true,
        "default_model" => "gemini-4-hydrogen",
        "default_model_available" => true
      )
      expect(provider["models"].map { |model| model["id"] }).to eq(%w[gemini-4-hydrogen])
      expect(provider["message"]).to include("Connected")
      expect(provider["checked_at"]).to be_present
      expect(response.body).not_to include(api_key)
    end

    it "returns a completed check with valid=false when the key is rejected" do
      stub_const("GEMINI_API_KEY", api_key)
      stub_request(:get, models_url)
        .with(query: { "pageSize" => "1000" }, headers: { "X-Goog-Api-Key" => api_key })
        .to_return(json_response(
          { "error" => { "message" => "API key not valid. Please pass a valid API key." } },
          status: 400
        ))

      post "/admin/ai_providers/gemini/check", headers: json_headers

      expect(response).to have_http_status(:ok)
      provider = JSON.parse(response.body)["provider"]
      expect(provider).to include("configured" => true, "valid" => false, "models" => [])
      expect(provider["message"]).to include("API key not valid")
    end

    it "returns a completed check when no key is configured" do
      stub_const("GEMINI_API_KEY", nil)

      post "/admin/ai_providers/gemini/check", headers: json_headers

      expect(response).to have_http_status(:ok)
      provider = JSON.parse(response.body)["provider"]
      expect(provider).to include("configured" => false, "valid" => nil, "models" => [])
      expect(provider["message"]).to include("No API key")
    end

    it "returns 404 for an unknown provider" do
      post "/admin/ai_providers/unknown/check", headers: json_headers

      expect(response).to have_http_status(:not_found)
      expect(JSON.parse(response.body)["errors"]).to contain_exactly("Unknown AI provider")
    end
  end
end
