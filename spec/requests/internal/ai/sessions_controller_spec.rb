# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Internal::Ai::Sessions", type: :request do
  let(:api_key) { "test-gemini-key" }
  let(:path) { "/internal/ai/sessions/session-1" }
  let(:json_headers) { { "ACCEPT" => "application/json" } }

  def signature_headers(method:, signed_path:, body: "", timestamp: Time.current.to_i.to_s)
    signature = Ai::Chat::InternalSignature.signature_for(
      secret: AI_STREAM_INTERNAL_SECRET,
      timestamp: timestamp,
      method: method,
      path: signed_path,
      body: body
    )

    json_headers.merge(
      "X-Internal-Timestamp" => timestamp,
      "X-Internal-Signature" => signature
    )
  end

  def create_store
    AiChatStore.create!(
      provider: "gemini",
      remote_id: "fileSearchStores/test-store",
      display_name: AI_CHAT_STORE_DISPLAY_NAME,
      status: "ready",
      corpus_version: Ai::Chat::CorpusManifest.version
    )
  end

  before do
    stub_const("GEMINI_API_KEY", api_key)
    AiChatStore.delete_all
  end

  it "returns the setup payload with a valid HMAC and no browser session" do
    create_store

    get path, headers: signature_headers(method: "GET", signed_path: path)

    expect(response).to have_http_status(:ok)
    body = JSON.parse(response.body)
    expect(body).to include(
      "session_id" => "session-1",
      "provider" => "gemini",
      "rag_store_id" => "fileSearchStores/test-store"
    )
    expect(body["system_prompt"]).to include("read-only product guide")
  end

  it "rejects a request with no signature" do
    get path, headers: json_headers

    expect(response).to have_http_status(:unauthorized)
    expect(JSON.parse(response.body)["errors"]).to contain_exactly("Unauthorized")
  end

  it "rejects a stale timestamp" do
    stale = (Time.current - Ai::Chat::InternalSignature::WINDOW_SECONDS - 1).to_i.to_s
    create_store

    get path, headers: signature_headers(
      method: "GET", signed_path: path, timestamp: stale
    )

    expect(response).to have_http_status(:unauthorized)
  end

  it "rejects a signature for a different path" do
    create_store

    get path, headers: signature_headers(
      method: "GET", signed_path: "/internal/ai/sessions/other"
    )

    expect(response).to have_http_status(:unauthorized)
  end

  it "returns a generic 503 when the assistant is not configured" do
    stub_const("GEMINI_API_KEY", nil)

    get path, headers: signature_headers(method: "GET", signed_path: path)

    expect(response).to have_http_status(:service_unavailable)
    body = JSON.parse(response.body)
    expect(body["errors"]).to contain_exactly("The assistant is not available right now.")
    expect(response.body).not_to include(api_key)
  end
end
