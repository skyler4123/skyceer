# frozen_string_literal: true

require "rails_helper"

RSpec.describe Ai::Chat::AdminStatusService do
  before do
    stub_const("GEMINI_API_KEY", "test-key")
    AiChatStore.delete_all
  end

  def create_store(**overrides)
    AiChatStore.create!(
      {
        provider: "gemini",
        remote_id: "fileSearchStores/test-store",
        display_name: AI_CHAT_STORE_DISPLAY_NAME,
        status: "ready",
        documents_count: 119,
        corpus_version: Ai::Chat::CorpusManifest.version,
        last_synced_at: Time.utc(2026, 12, 7, 7, 0, 0)
      }.merge(overrides)
    )
  end

  it "returns the store status for the configured provider" do
    create_store

    payload = described_class.call

    expect(payload).to include(
      provider: "gemini",
      label: "Gemini",
      configured: true,
      model: "gemini-4-hydrogen"
    )
    expect(payload[:store]).to include(
      status: "ready",
      documents_count: 119,
      corpus_version: Ai::Chat::CorpusManifest.version,
      last_synced_at: "2026-12-07T07:00:00Z",
      stale: false,
      stale_sync: false
    )
  end

  it "returns a pending store when no sync has run" do
    payload = described_class.call

    expect(payload[:store]).to include(
      status: "pending",
      documents_count: 0,
      corpus_version: nil,
      last_synced_at: nil,
      stale: false,
      stale_sync: false
    )
  end

  it "marks a syncing store with an old heartbeat as stale_sync" do
    store = create_store(status: "syncing")
    store.update_columns(updated_at: 16.minutes.ago)

    expect(described_class.call[:store]).to include(status: "syncing", stale_sync: true)
  end

  it "does not mark a recent syncing store as stale_sync" do
    create_store(status: "syncing")

    expect(described_class.call[:store]).to include(status: "syncing", stale_sync: false)
  end

  it "raises NotConfigured for an unknown provider" do
    stub_const("AI_CHAT_PROVIDER", "other")

    expect { described_class.call }.to raise_error(Ai::Chat::NotConfigured)
  end
end
