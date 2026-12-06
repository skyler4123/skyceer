# frozen_string_literal: true

require "rails_helper"

RSpec.feature "Companies::AiAssistants Show", :webmock, type: :feature, js: true do
  let(:company) { create(:company) }
  let(:owner) { company.user }
  let(:api_key) { "test-gemini-key" }
  let(:generate_url) { "#{GEMINI_API_BASE_URL}/models/#{Ai::GeminiService::DEFAULT_MODEL}:generateContent" }

  before do
    sign_in(owner)
    stub_const("GEMINI_API_KEY", api_key)
    seed_client_cache!
  end

  def seed_client_cache!
    page.execute_script("localStorage.clear()")

    company_data = JSON.parse(company.to_json).merge(
      "property_mappings" => [], "table_configs" => [], "categories" => [],
      "branches" => [], "departments" => [], "roles" => []
    )
    payload = {
      user: JSON.parse(owner.to_json),
      companies: [ company_data ],
      enums: {}, employees: []
    }

    page.execute_script("localStorage.setItem('client_cache_data', arguments[0])", payload.to_json)
    page.execute_script("localStorage.setItem('client_cache_version', 'forced')")
    page.execute_script("document.cookie = 'client_cache_version=forced; path=/'")
    page.execute_script("localStorage.setItem('open-cache-sidebar', 'sidebar')")
  end

  def stub_generate(text, status: 200)
    stub_request(:post, generate_url)
      .with(headers: { "X-Goog-Api-Key" => api_key })
      .to_return(
        status: status,
        body: {
          "candidates" => [
            { "content" => { "parts" => [ { "text" => text } ] }, "finishReason" => "STOP" }
          ]
        }.to_json,
        headers: { "Content-Type" => "application/json" }
      )
  end

  scenario "opens from the AI Assistant sidebar group" do
    visit company_dashboards_path(company)

    within("aside", visible: :all) do
      find("details[data-sidebar-group='ai_assistant'] summary", visible: :all).click
      click_link "Chat"
    end

    expect(page).to have_current_path(company_ai_assistant_path(company))
    expect(page).to have_content("Start a conversation", wait: 10)
    expect(page).to have_selector("details[data-sidebar-group='ai_assistant'][open]", visible: :all)
  end

  scenario "shows the empty state with example prompts" do
    visit company_ai_assistant_path(company)

    expect(page).to have_content("Start a conversation", wait: 10)
    expect(page).to have_button("Explain a business term in simple words")
    expect(page).to have_button("Draft a short message to a customer")
    expect(page).to have_button("Give me ideas to improve customer service")
    expect(page).to have_selector("[data-ai-assistant-send][aria-label='Send'][disabled]", wait: 10)
  end

  scenario "renders Vietnamese labels" do
    page.execute_script("localStorage.setItem('languageCode', 'vi')")
    visit company_ai_assistant_path(company)

    expect(page).to have_content("Bắt đầu trò chuyện", wait: 10)
    expect(page).to have_selector("[data-ai-assistant-send][aria-label='Gửi'][disabled]", wait: 10)
  end

  scenario "sends a question and renders the sanitized answer" do
    stub_generate("Here is **the answer**.<script>alert('x')</script>")

    visit company_ai_assistant_path(company)
    fill_in "ai-assistant-input", with: "What is Skyceer?"
    find("[data-ai-assistant-send]").click

    expect(page).to have_selector("[data-ai-assistant-message='user']", text: "What is Skyceer?", wait: 10)
    expect(page).to have_selector("[data-ai-assistant-message='assistant'] strong", text: "the answer", wait: 10)
    expect(page).to have_no_selector("[data-ai-assistant-messages] script")
    expect(page).to have_button("New chat")
  end

  scenario "sends with Enter" do
    stub_generate("Enter answer")

    visit company_ai_assistant_path(company)
    fill_in "ai-assistant-input", with: "Question"
    find("[data-ai-assistant-input]").send_keys(:enter)

    expect(page).to have_selector("[data-ai-assistant-message='user']", text: "Question", wait: 10)
    expect(page).to have_content("Enter answer", wait: 10)
  end

  scenario "keeps working after a long assistant answer" do
    long_answer = "Long answer. " * 400

    stub_request(:post, generate_url).to_return(
      {
        status: 200,
        body: {
          "candidates" => [
            { "content" => { "parts" => [ { "text" => long_answer } ] }, "finishReason" => "STOP" }
          ]
        }.to_json,
        headers: { "Content-Type" => "application/json" }
      },
      {
        status: 200,
        body: {
          "candidates" => [
            { "content" => { "parts" => [ { "text" => "Second answer" } ] }, "finishReason" => "STOP" }
          ]
        }.to_json,
        headers: { "Content-Type" => "application/json" }
      }
    )

    visit company_ai_assistant_path(company)
    fill_in "ai-assistant-input", with: "First question"
    find("[data-ai-assistant-send]").click
    expect(page).to have_content("Long answer.", wait: 10)

    fill_in "ai-assistant-input", with: "Follow-up"
    find("[data-ai-assistant-send]").click

    expect(page).to have_content("Second answer", wait: 10)
  end

  scenario "shows the not-configured message" do
    stub_const("GEMINI_API_KEY", nil)

    visit company_ai_assistant_path(company)
    fill_in "ai-assistant-input", with: "Hello"
    find("[data-ai-assistant-send]").click

    expect(page).to have_content(
      "The AI assistant is not configured. Ask an administrator to add the Gemini API key.",
      wait: 10
    )
    expect(page).to have_button("Retry")
  end

  scenario "shows a retry bubble when the provider is busy" do
    stub_request(:post, generate_url).to_return(
      {
        status: 429,
        body: { "error" => { "message" => "Quota exceeded" } }.to_json,
        headers: { "Content-Type" => "application/json" }
      },
      {
        status: 200,
        body: {
          "candidates" => [
            { "content" => { "parts" => [ { "text" => "Back online" } ] }, "finishReason" => "STOP" }
          ]
        }.to_json,
        headers: { "Content-Type" => "application/json" }
      }
    )

    visit company_ai_assistant_path(company)
    fill_in "ai-assistant-input", with: "Hello"
    find("[data-ai-assistant-send]").click

    expect(page).to have_selector("[data-ai-assistant-error]", wait: 10)
    expect(page).to have_content("The AI assistant is busy right now. Please try again in a moment.")
    expect(page).to have_button("Retry")

    click_button "Retry"

    expect(page).to have_content("Back online", wait: 10)
    expect(page).to have_no_selector("[data-ai-assistant-error]")
  end

  scenario "New chat clears the conversation" do
    stub_generate("First answer")

    visit company_ai_assistant_path(company)
    fill_in "ai-assistant-input", with: "Hello"
    find("[data-ai-assistant-send]").click
    expect(page).to have_content("First answer", wait: 10)

    click_button "New chat"

    expect(page).to have_no_content("First answer")
    expect(page).to have_content("Start a conversation")
  end
end
