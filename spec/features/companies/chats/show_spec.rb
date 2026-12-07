# frozen_string_literal: true

require "rails_helper"
require "socket"

# Tiny SSE server for the feature spec. WEBrick is not a dependency of this
# app, and the browser only needs one streaming route plus CORS preflight.
class ChatSseStub
  attr_reader :port

  def initialize(text: "Open **Catalog** → **Products**.")
    @text = text
    @server = TCPServer.new("127.0.0.1", 0)
    @port = @server.addr[1]
    @thread = Thread.new { accept_loop }
    @thread.abort_on_exception = false
  end

  def stop
    @server.close
    @thread.kill
  rescue IOError
    nil
  end

  private

  def accept_loop
    loop do
      client = @server.accept
      Thread.new(client) { |socket| handle(socket) }
    rescue IOError, Errno::EBADF
      break
    end
  end

  def handle(client)
    request_line = client.gets
    return unless request_line

    headers = {}
    while (line = client.gets)
      break if line == "\r\n"

      key, value = line.split(":", 2)
      headers[key.downcase] = value.to_s.strip
    end

    if request_line.start_with?("OPTIONS ")
      client.write("HTTP/1.1 204 No Content\r\n" \
        "Access-Control-Allow-Origin: *\r\n" \
        "Access-Control-Allow-Headers: authorization, content-type\r\n" \
        "Access-Control-Allow-Methods: POST, OPTIONS\r\n" \
        "Access-Control-Max-Age: 600\r\n" \
        "Content-Length: 0\r\n" \
        "Connection: close\r\n\r\n")
      return
    end

    length = headers["content-length"].to_i
    client.read(length) if length.positive?

    body = "data: #{ { text: @text, done: false }.to_json }\n\n" \
      "data: #{ { sources: [ "Catalog → Products" ], done: true }.to_json }\n\n"
    client.write("HTTP/1.1 200 OK\r\n" \
      "Content-Type: text/event-stream\r\n" \
      "Cache-Control: no-cache\r\n" \
      "Access-Control-Allow-Origin: *\r\n" \
      "Content-Length: #{body.bytesize}\r\n" \
      "Connection: close\r\n\r\n#{body}")
  ensure
    client&.close
  end
end

RSpec.feature "Companies::Chats Show", type: :feature, js: true do
  let(:company) { create(:company) }
  let(:owner) { company.user }
  let(:chat_text) { "Open **Catalog** → **Products**." }
  let!(:stub_server) { ChatSseStub.new(text: chat_text) }

  around do |example|
    example.run
  ensure
    stub_server.stop
    AiChatStore.delete_all
  end

  before do
    stub_const("GEMINI_API_KEY", "test-gemini-key")
    stub_const("AI_CHAT_STREAM_URL", "http://127.0.0.1:#{stub_server.port}")
    AiChatStore.create!(
      provider: "gemini",
      remote_id: "fileSearchStores/test-store",
      display_name: AI_CHAT_STORE_DISPLAY_NAME,
      status: "ready",
      corpus_version: Ai::Chat::CorpusManifest.version
    )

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

  scenario "employee sends a message and sees the streamed answer and sources" do
    visit company_chat_path(company)

    expect(page).to have_content("AI Assistant", wait: 10)
    expect(page).to have_css("deep-chat[data-chat-ready='true']", wait: 10)

    page.execute_script(
      "document.querySelector('deep-chat').submitUserMessage({text: 'Where do I add a product?'})"
    )

    expect(page).to have_content("Catalog → Products", wait: 10)
    text = page.evaluate_script(
      "document.querySelector('deep-chat').getMessages().map((message) => message.text || '').join(' ')"
    )
    expect(text).to include("Open **Catalog** → **Products**.")
  end

  scenario "a second tab takes over and locks the first tab" do
    visit company_chat_path(company)
    expect(page).to have_css("deep-chat[data-chat-ready='true']", wait: 10)
    expect(page).to have_css("[data-chat-state='idle']")

    second = open_new_window
    within_window(second) do
      visit company_chat_path(company)
      expect(page).to have_css("deep-chat[data-chat-ready='true']", wait: 10)
      expect(page).to have_css("[data-chat-state='locked']")
      expect(page).to have_content("The assistant is open in another tab.")

      click_button "Use here"

      expect(page).to have_css("[data-chat-state='idle']", wait: 10)
    end

    expect(page).to have_css("[data-chat-state='locked']", wait: 10)
    expect(page).to have_content("The assistant is open in another tab.")
  end

  scenario "works when crypto.randomUUID is unavailable" do
    script_id = page.driver.browser.execute_cdp(
      "Page.addScriptToEvaluateOnNewDocument",
      source: "window.crypto.randomUUID = undefined"
    )

    visit company_chat_path(company)

    expect(page).to have_css("deep-chat[data-chat-ready='true']", wait: 10)
    page.execute_script(
      "document.querySelector('deep-chat').submitUserMessage({text: 'Where do I add a product?'})"
    )
    expect(page).to have_content("Catalog → Products", wait: 10)
  ensure
    page.driver.browser.execute_cdp(
      "Page.removeScriptToEvaluateOnNewDocument",
      identifier: script_id.is_a?(Hash) ? script_id["identifier"] : script_id
    ) if script_id
  end

  scenario "refreshes an expired session token transparently" do
    visit company_chat_path(company)
    expect(page).to have_css("deep-chat[data-chat-ready='true']", wait: 10)

    page.execute_script(<<~JS)
      const element = document.querySelector('[data-controller="companies--chats--show"]')
      const controller = window.Stimulus.getControllerForElementAndIdentifier(
        element, "companies--chats--show"
      )
      controller.session.expiresAt = Date.now() - 1
    JS

    page.execute_script(
      "document.querySelector('deep-chat').submitUserMessage({text: 'Where do I add a product?'})"
    )

    expect(page).to have_content("Catalog → Products", wait: 10)
    text = page.evaluate_script(
      "document.querySelector('deep-chat').getMessages().map((message) => message.text || '').join(' ')"
    )
    expect(text).to include("Open **Catalog** → **Products**.")
  end

  scenario "removes provider URLs from the final answer" do
    custom_server = ChatSseStub.new(
      text: "Read [this page](https://example.com/secret) or https://example.com/raw."
    )
    stub_const("AI_CHAT_STREAM_URL", "http://127.0.0.1:#{custom_server.port}")

    visit company_chat_path(company)
    expect(page).to have_css("deep-chat[data-chat-ready='true']", wait: 10)

    page.execute_script(
      "document.querySelector('deep-chat').submitUserMessage({text: 'Where do I add a product?'})"
    )

    expect(page).to have_content("Catalog → Products", wait: 10)
    text = page.evaluate_script(
      "document.querySelector('deep-chat').getMessages().map((message) => message.text || '').join(' ')"
    )
    expect(text).not_to include("https://example.com")
  ensure
    custom_server&.stop
  end

  scenario "shows the unavailable state when the assistant is not configured" do
    stub_const("GEMINI_API_KEY", nil)

    visit company_chat_path(company)

    expect(page).to have_content("The assistant is not available right now.", wait: 10)
  end

  scenario "New chat clears the conversation" do
    visit company_chat_path(company)
    expect(page).to have_css("deep-chat[data-chat-ready='true']", wait: 10)

    page.execute_script(
      "document.querySelector('deep-chat').submitUserMessage({text: 'Where do I add a product?'})"
    )
    expect(page).to have_content("Catalog → Products", wait: 10)

    click_button "New chat"

    expect(page.evaluate_script("document.querySelector('deep-chat').getMessages().length")).to eq(0)
  end
end
