# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Internal::Ai::ChatConfigs", type: :request do
  let(:company) { create(:company) }
  let(:user) { company.user }
  let(:employee) { company.employees.find_by(user: user) }
  let(:token) do
    Ai::Chat::Token.issue(user: user, employee: employee, company: company)
  end
  let(:headers) do
    {
      "X-Internal-Auth" => AI_INTERNAL_SECRET,
      "Authorization" => "Bearer #{token}"
    }
  end

  def get_config(override = {})
    get internal_ai_chat_config_path, headers: headers.merge(override)
  end

  it "returns the active Gemini configuration for a valid internal call" do
    get_config

    expect(response).to have_http_status(:ok)
    expect(response.headers["Cache-Control"]).to include("no-store")
    expect(response.parsed_body).to include(
      "provider" => "gemini",
      "model" => Ai::Chat::Config::MODEL,
      "base_url" => Ai::GeminiService.base_url,
      "user_id" => user.id,
      "company_id" => company.id
    )
    expect(response.parsed_body["api_key"]).to eq(GEMINI_API_KEY)
    expect(response.parsed_body["system_prompt"]).to include("Skyceer")
  end

  it "rejects a missing internal secret" do
    get_config("X-Internal-Auth" => nil)

    expect(response).to have_http_status(:unauthorized)
  end

  it "rejects a wrong internal secret" do
    get_config("X-Internal-Auth" => "wrong-secret")

    expect(response).to have_http_status(:unauthorized)
  end

  it "rejects a missing bearer token" do
    get_config("Authorization" => nil)

    expect(response).to have_http_status(:unauthorized)
  end

  it "rejects an expired bearer token" do
    expired = Ai::Chat::Token.issue(
      user: user,
      employee: employee,
      company: company,
      now: Time.current - Ai::Chat::Config::TOKEN_TTL - 5
    )

    get_config("Authorization" => "Bearer #{expired}")

    expect(response).to have_http_status(:unauthorized)
  end

  it "rejects a token whose employee no longer belongs to the company" do
    other_company = create(:company)
    other_employee = other_company.employees.find_by(user: other_company.user)
    mismatched = Ai::Chat::Token.issue(
      user: other_company.user,
      employee: other_employee,
      company: company
    )

    get_config("Authorization" => "Bearer #{mismatched}")

    expect(response).to have_http_status(:unauthorized)
  end

  it "reports an unconfigured provider" do
    stub_const("GEMINI_API_KEY", nil)
    get_config

    expect(response).to have_http_status(:service_unavailable)
    expect(response.parsed_body["errors"].join).to include("not configured")
  end

  context "when the company is suspended" do
    let(:company) { create(:company) }

    before { company.update!(workflow_status: :suspend) }

    it "refuses to hand out the provider key" do
      get_config

      expect(response).to have_http_status(:forbidden)
      expect(response.parsed_body["errors"].join).to include("suspended")
    end
  end
end
