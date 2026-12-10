# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Internal::Ai::RuntimeConfigs", type: :request do
  let(:headers) do
    {
      "X-Internal-Auth" => AI_INTERNAL_SECRET,
      "X-Config-Auth" => AI_STREAM_TOKEN_SECRET
    }
  end

  it "returns the provider, model, key, and limits for the streamer" do
    get internal_ai_runtime_config_path, headers: headers

    expect(response).to have_http_status(:ok)
    expect(response.headers["Cache-Control"]).to include("no-store")
    expect(response.parsed_body).to include(
      "provider" => "gemini",
      "model" => Ai::Chat::Config::MODEL,
      "api_key" => GEMINI_API_KEY,
      "base_url" => GEMINI_API_BASE_URL,
      "max_output_tokens" => Ai::Chat::Config::MAX_OUTPUT_TOKENS,
      "temperature" => Ai::Chat::Config::TEMPERATURE,
      "config_version" => Digest::SHA256.hexdigest(GEMINI_API_KEY)[0, 8]
    )
  end

  it "rejects a missing internal secret" do
    get internal_ai_runtime_config_path, headers: headers.merge("X-Internal-Auth" => nil)

    expect(response).to have_http_status(:unauthorized)
    expect(response.parsed_body["errors"]).to be_present
  end

  it "rejects a wrong internal secret" do
    get internal_ai_runtime_config_path, headers: headers.merge("X-Internal-Auth" => "wrong")

    expect(response).to have_http_status(:unauthorized)
  end

  it "rejects a missing config secret so the key needs both service secrets" do
    get internal_ai_runtime_config_path, headers: headers.merge("X-Config-Auth" => nil)

    expect(response).to have_http_status(:unauthorized)
  end

  it "reports an unconfigured provider without leaking a key" do
    stub_const("GEMINI_API_KEY", nil)

    get internal_ai_runtime_config_path, headers: headers

    expect(response).to have_http_status(:service_unavailable)
    expect(response.parsed_body["errors"].join).to include("not configured")
    expect(response.parsed_body).not_to have_key("api_key")
  end
end
