# frozen_string_literal: true

require "rails_helper"

RSpec.feature "Admin::AiProviders", :webmock, type: :feature, js: true do
  let(:admin) { create(:user, :admin) }
  let(:company_owner) { create(:user, :company_owner) }
  let(:api_key) { "test-gemini-key" }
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
        }
      ]
    }
  end

  def json_response(body, status: 200)
    { status: status, body: body.to_json, headers: { "Content-Type" => "application/json" } }
  end

  def stub_models
    stub_request(:get, models_url)
      .with(
        query: { "pageSize" => "1000" },
        headers: { "X-Goog-Api-Key" => api_key }
      )
      .to_return(json_response(models_body))
  end

  scenario "admin sees Gemini as not configured when no key is set" do
    stub_const("GEMINI_API_KEY", nil)
    sign_in(admin)

    visit admin_ai_providers_path

    expect(page).to have_content("AI Providers", wait: 10)
    expect(page).to have_content("Gemini")
    expect(page).to have_content("Not configured")
    expect(page).to have_content("No Gemini API key is configured", wait: 5)
    expect(page).to have_button("Check connection", disabled: true)
    expect(page).to have_link("AI Providers", href: admin_ai_providers_path)
  end

  scenario "admin sees the read-only documentation context" do
    stub_const("GEMINI_API_KEY", nil)
    sign_in(admin)

    visit admin_ai_providers_path

    expect(page).to have_content("Documentation context", wait: 10)
    expect(page).to have_content(/corpus version/i)
    expect(page).to have_button("Check connection", disabled: true)
    expect(page).not_to have_button("Upload documentation")
  end

  scenario "admin checks a valid key and sees the available models" do
    stub_const("GEMINI_API_KEY", api_key)
    stub_models
    sign_in(admin)

    visit admin_ai_providers_path

    expect(page).to have_content("Gemini", wait: 10)
    expect(page).to have_content("Not checked")
    expect(page).not_to have_content(api_key)

    click_button "Check connection"

    expect(page).to have_content("Connected", wait: 10)
    expect(page).to have_content("Models available (1)", wait: 5)

    find("summary", text: "Models available (1)").click

    expect(page).to have_content("Gemini 4 Hydrogen")
    expect(page).to have_content("gemini-4-hydrogen")
    expect(page).to have_content("Checked", wait: 5)
  end

  scenario "admin sees a rejected key without a redirect" do
    stub_const("GEMINI_API_KEY", api_key)
    stub_request(:get, models_url)
      .with(query: { "pageSize" => "1000" }, headers: { "X-Goog-Api-Key" => api_key })
      .to_return(json_response(
        { "error" => { "message" => "API key not valid. Please pass a valid API key." } },
        status: 400
      ))
    sign_in(admin)

    visit admin_ai_providers_path

    click_button "Check connection"

    expect(page).to have_content("Key rejected", wait: 10)
    expect(page).to have_content("API key not valid", wait: 5)
    expect(page).to have_current_path(admin_ai_providers_path)
  end

  scenario "non-admin user is redirected to root" do
    sign_in(company_owner)

    visit admin_ai_providers_path

    expect(page).to have_current_path(root_path, wait: 5)
  end
end
