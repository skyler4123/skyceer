# frozen_string_literal: true

require "rails_helper"

RSpec.feature "Admin::AiProviders", :webmock, type: :feature, js: true do
  let(:admin) { create(:user, :admin) }
  let(:company_owner) { create(:user, :company_owner) }
  let(:api_key) { "test-gemini-key" }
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

  let(:check_body) do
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

  def stub_check(body = check_body)
    stub_request(:post, check_url)
      .with(headers: { "X-Internal-Auth" => AI_INTERNAL_SECRET })
      .to_return(json_response(body))
  end

  scenario "admin sees the documentation context and streamer status" do
    stub_const("GEMINI_API_KEY", api_key)
    stub_status
    sign_in(admin)

    visit admin_ai_providers_path

    expect(page).to have_content("AI Providers", wait: 10)
    expect(page).to have_content("Gemini")
    expect(page).to have_content(/documentation context/i)
    expect(page).to have_content(/corpus version/i)
    expect(page).to have_content("Config in sync")
    expect(page).to have_content(/questions today \(utc\)/i)
    expect(page).to have_content("8,200")
    expect(page).not_to have_content(api_key)
    expect(page).to have_link("AI Providers", href: admin_ai_providers_path)
  end

  scenario "admin sees an unreachable streamer without a crash" do
    stub_const("GEMINI_API_KEY", api_key)
    stub_request(:get, status_url).to_raise(Faraday::ConnectionFailed.new("down"))
    sign_in(admin)

    visit admin_ai_providers_path

    expect(page).to have_content("Unreachable", wait: 10)
    expect(page).to have_content("Start the ai_stream service")
  end

  scenario "admin checks a valid key and sees the available models" do
    stub_const("GEMINI_API_KEY", api_key)
    stub_status
    stub_check
    sign_in(admin)

    visit admin_ai_providers_path

    expect(page).to have_content("Gemini", wait: 10)
    expect(page).to have_content("Not checked")

    click_button "Check connection"

    expect(page).to have_content("Connected", wait: 10)
    expect(page).to have_content("Models available (1)", wait: 5)

    find("summary", text: "Models available (1)").click

    expect(page).to have_content("Gemini 3.5 Flash Lite")
    expect(page).to have_content("gemini-3.5-flash-lite")
    expect(page).to have_content("Checked", wait: 5)
  end

  scenario "admin sees a rejected key without a redirect" do
    stub_const("GEMINI_API_KEY", api_key)
    stub_status
    stub_check(
      {
        "valid" => false,
        "message" => "The AI provider rejected the request.",
        "checked_at" => "2026-12-10T07:05:00Z",
        "key_fingerprint" => fingerprint,
        "models" => []
      }
    )
    sign_in(admin)

    visit admin_ai_providers_path

    click_button "Check connection"

    expect(page).to have_content("Key rejected", wait: 10)
    expect(page).to have_content("The AI provider rejected the request.", wait: 5)
    expect(page).to have_current_path(admin_ai_providers_path)
  end

  scenario "admin sees Gemini as not configured when no key is set" do
    stub_const("GEMINI_API_KEY", nil)
    stub_status(status_body.merge("configured" => false, "key_fingerprint" => nil))
    sign_in(admin)

    visit admin_ai_providers_path

    expect(page).to have_content("Gemini", wait: 10)
    expect(page).to have_content("Not configured")
    expect(page).to have_content("No Gemini API key is configured", wait: 5)
    expect(page).to have_button("Check connection", disabled: true)
  end

  scenario "non-admin user is redirected to root" do
    sign_in(company_owner)

    visit admin_ai_providers_path

    expect(page).to have_current_path(root_path, wait: 5)
  end
end
