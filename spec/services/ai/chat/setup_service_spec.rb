# frozen_string_literal: true

require "rails_helper"

RSpec.describe Ai::Chat::SetupService do
  let(:api_key) { "test-gemini-key" }

  def create_store(**overrides)
    AiChatStore.create!(
      {
        provider: "gemini",
        remote_id: "fileSearchStores/test-store",
        display_name: AI_CHAT_STORE_DISPLAY_NAME,
        status: "ready",
        corpus_version: Ai::Chat::CorpusManifest.version
      }.merge(overrides)
    )
  end

  before do
    stub_const("GEMINI_API_KEY", api_key)
    AiChatStore.delete_all
  end

  it "returns the provider setup for a configured store" do
    store = create_store

    payload = described_class.call(session_id: "session-1")

    expect(payload).to include(
      session_id: "session-1",
      provider: "gemini",
      model: "gemini-4-hydrogen",
      api_key: api_key,
      base_url: GEMINI_API_BASE_URL,
      rag_store_id: store.remote_id,
      max_output_tokens: AI_CHAT_MAX_OUTPUT_TOKENS,
      temperature: AI_CHAT_TEMPERATURE,
      corpus_version: Ai::Chat::CorpusManifest.version
    )
    expect(payload[:system_prompt]).to include("read-only product guide")
    expect(payload[:system_prompt]).to include("System → Help Center")
  end

  it "is available when the key and store are present" do
    create_store

    expect(described_class.available?).to be(true)
  end

  it "is not available without a configured key" do
    stub_const("GEMINI_API_KEY", nil)
    create_store

    expect(described_class.available?).to be(false)
  end

  it "is not available without a synced store" do
    expect(described_class.available?).to be(false)
  end

  it "raises NotConfigured for an unknown provider" do
    stub_const("AI_CHAT_PROVIDER", "other")
    create_store

    expect { described_class.call(session_id: "session-1") }.to raise_error(Ai::Chat::NotConfigured)
  end

  it "raises NotConfigured when the key is missing" do
    stub_const("GEMINI_API_KEY", nil)
    create_store

    expect { described_class.call(session_id: "session-1") }.to raise_error(Ai::Chat::NotConfigured)
  end

  it "raises NotConfigured when the store is missing" do
    expect { described_class.call(session_id: "session-1") }.to raise_error(Ai::Chat::NotConfigured)
  end
end
