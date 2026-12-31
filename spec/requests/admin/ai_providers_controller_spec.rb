# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Admin::AiProviders", :webmock, type: :request do
  let(:admin) { create(:user, :admin) }
  let(:company_owner) { create(:user, :company_owner) }
  let(:api_key) { "test-gemini-key" }
  let(:json_headers) { { "ACCEPT" => "application/json" } }
  let(:status_url) { "#{AI_STREAM_INTERNAL_URL}/internal/ai/status" }
  let(:check_url) { "#{AI_STREAM_INTERNAL_URL}/internal/ai/check" }
  let(:fingerprint) { Digest::SHA256.hexdigest(api_key)[0, 8] }

  let(:corpus) do
    {
      "version" => 11,
      "files" => 119,
      "roots" => 4,
      "pages" => 94,
      "faq" => 20,
      "labels" => 1,
      "entries" => 115,
      "catalog_chars" => 36_000
    }
  end

  let(:status_body) do
    {
      "provider" => "gemini",
      "model" => Ai::Chat::Config::MODEL,
      "configured" => true,
      "key_fingerprint" => fingerprint,
      "config_refreshed_at" => "2026-12-10T07:00:00Z",
      "corpus" => corpus,
      "corpus_loaded_at" => "2026-12-10T06:00:00Z",
      "last_usage" => { "input_tokens" => 8_200, "output_tokens" => 640, "total_tokens" => 8_840 },
      "uptime_seconds" => 120
    }
  end

  let(:models_body) do
    {
      "valid" => true,
      "message" => "Connected. 1 model available.",
      "checked_at" => "2026-12-10T07:05:00Z",
      "key_fingerprint" => fingerprint,
      "models" => [
        {
          "id" => "gemini-3.5-flash-lite",
          "name" => "Gemini 3.5 Flash Lite",
          "input_token_limit" => 1_048_576,
          "output_token_limit" => 65_536,
          "supported_methods" => %w[generateContent]
        }
      ]
    }
  end

  def json_response(body, status: 200)
    { status: status, body: body.to_json, headers: { "Content-Type" => "application/json" } }
  end

  def stub_status(body = status_body)
    stub_request(:get, status_url)
      .with(headers: { "X-Internal-Auth" => AI_INTERNAL_SECRET })
      .to_return(json_response(body))
  end

  def stub_check(body = models_body, status: 200)
    stub_request(:post, check_url)
      .with(headers: { "X-Internal-Auth" => AI_INTERNAL_SECRET })
      .to_return(json_response(body, status: status))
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

      it "merges Rails config with the streamer status and local usage" do
        stub_const("GEMINI_API_KEY", api_key)
        provider_company = create(:company)
        AiChatMessage.create!(
          company: provider_company,
          content: "How do I add a branch?",
          ai_chat_conversation: AiChatConversation.create!(company: provider_company)
        )
        stub_status

        get "/admin/ai_providers", headers: json_headers

        expect(response).to have_http_status(:ok)
        provider = JSON.parse(response.body)["providers"].first

        expect(provider).to include(
          "key" => "gemini",
          "label" => "Gemini",
          "configured" => true,
          "model" => Ai::Chat::Config::MODEL,
          "base_url" => Ai::Chat::Config::BASE_URL,
          "key_fingerprint" => fingerprint
        )
        expect(provider.dig("streamer", "reachable")).to be(true)
        expect(provider.dig("streamer", "in_sync")).to be(true)
        expect(provider.dig("streamer", "corpus")).to include(
          "version" => 11, "files" => 119, "pages" => 94, "faq" => 20
        )
        expect(provider.dig("usage", "questions_today")).to eq(1)
        expect(provider.dig("usage", "questions_week")).to eq(1)
        expect(provider.dig("usage", "limits")).to eq(
          "per_minute" => 5, "per_employee_day" => 50
        )
        expect(response.body).not_to include(api_key)
      end

      it "reports an out-of-sync streamer key" do
        stub_const("GEMINI_API_KEY", api_key)
        stub_status(status_body.merge("key_fingerprint" => "deadbeef"))

        get "/admin/ai_providers", headers: json_headers

        provider = JSON.parse(response.body)["providers"].first
        expect(provider.dig("streamer", "in_sync")).to be(false)
      end

      it "degrades to unreachable when the streamer is down" do
        stub_const("GEMINI_API_KEY", api_key)
        stub_request(:get, status_url).to_raise(Faraday::ConnectionFailed.new("down"))

        get "/admin/ai_providers", headers: json_headers

        expect(response).to have_http_status(:ok)
        provider = JSON.parse(response.body)["providers"].first
        expect(provider.dig("streamer", "reachable")).to be(false)
        expect(provider["configured"]).to be(true)
        expect(provider.dig("usage", "questions_today")).to be_a(Integer)
      end

      it "reports an unconfigured provider" do
        stub_const("GEMINI_API_KEY", nil)
        stub_status(status_body.merge("configured" => false, "key_fingerprint" => nil))

        get "/admin/ai_providers", headers: json_headers

        provider = JSON.parse(response.body)["providers"].first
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

  describe "POST /admin/ai_providers/:id/check" do
    before do
      get sign_in_for_test_path(email: admin.email)
      stub_const("GEMINI_API_KEY", api_key)
    end

    it "proxies the check to the streamer and returns the live result" do
      gemini_request = stub_request(:get, %r{generativelanguage\.googleapis\.com})
      stub_check

      post "/admin/ai_providers/gemini/check", headers: json_headers

      expect(response).to have_http_status(:ok)
      provider = JSON.parse(response.body)["provider"]

      expect(provider).to include(
        "valid" => true,
        "configured" => true,
        "label" => "Gemini",
        "key_fingerprint" => fingerprint
      )
      expect(provider["models"].first).to include(
        "id" => "gemini-3.5-flash-lite",
        "input_token_limit" => 1_048_576
      )
      expect(provider["message"]).to include("Connected")
      expect(gemini_request).not_to have_been_made
      expect(response.body).not_to include(api_key)
    end

    it "returns valid=false when the key is rejected" do
      stub_check(
        {
          "valid" => false,
          "message" => "The AI provider rejected the request.",
          "checked_at" => "2026-12-10T07:05:00Z",
          "key_fingerprint" => fingerprint,
          "models" => []
        }
      )

      post "/admin/ai_providers/gemini/check", headers: json_headers

      expect(response).to have_http_status(:ok)
      provider = JSON.parse(response.body)["provider"]
      expect(provider).to include("valid" => false, "models" => [])
      expect(provider["message"]).to include("rejected")
    end

    it "returns 503 when the streamer is unreachable" do
      stub_request(:post, check_url).to_raise(Faraday::ConnectionFailed.new("down"))

      post "/admin/ai_providers/gemini/check", headers: json_headers

      expect(response).to have_http_status(:service_unavailable)
      expect(JSON.parse(response.body)["errors"].join).to include("unreachable")
    end

    it "returns 404 for an unknown provider" do
      post "/admin/ai_providers/unknown/check", headers: json_headers

      expect(response).to have_http_status(:not_found)
      expect(JSON.parse(response.body)["errors"]).to contain_exactly("Unknown AI provider")
    end
  end
end
