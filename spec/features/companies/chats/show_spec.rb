# frozen_string_literal: true

require "rails_helper"

RSpec.feature "Companies::Chats Show", type: :feature, js: true do
  let(:company) { create(:company) }
  let(:owner) { company.user }

  before do
    stub_const("AI_STREAM_URL", "/test/ai_stream")
    sign_in(owner)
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
  end

  def open_chat
    visit company_chat_path(company)
    expect(page).to have_selector("deep-chat", wait: 15)

    page.document.synchronize(Capybara.default_max_wait_time) do
      ready = page.evaluate_script(
        "typeof document.querySelector('deep-chat')?.submitUserMessage === 'function'"
      )
      raise Capybara::ExpectationNotMet, "deep-chat is not ready" unless ready
    end
  end

  def submit_message(text)
    page.execute_script(
      "document.querySelector('deep-chat').submitUserMessage({text: arguments[0]})",
      text
    )
  end

  scenario "opens from the AI Assistant group and mounts the chat" do
    visit company_dashboards_path(company)

    expect(page).to have_link("Chat", href: company_chat_path(company), visible: :all, wait: 10)

    visit company_chat_path(company)

    expect(page).to have_current_path(company_chat_path(company))
    expect(page).to have_content("Chat", wait: 10)
    expect(page).to have_selector("deep-chat", wait: 15)
  end

  scenario "streams an assistant answer into the chat" do
    open_chat
    submit_message("Hello")

    page.document.synchronize(Capybara.default_max_wait_time) do
      messages = page.evaluate_script("document.querySelector('deep-chat').getMessages()")
      found = messages.any? { |message| message["text"].to_s.include?("Hello from the test stream.") }
      raise Capybara::ExpectationNotMet, "streamed answer not rendered" unless found
    end
  end

  scenario "surfaces a stream error without leaving the page" do
    stub_const("AI_STREAM_URL", "/test/ai_stream_error")
    open_chat
    submit_message("Hello")

    expect(page).to have_content("The AI assistant is unavailable.", wait: 10)
    expect(page).to have_current_path(company_chat_path(company))
  end
end
