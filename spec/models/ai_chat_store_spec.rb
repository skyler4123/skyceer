# frozen_string_literal: true

require "rails_helper"

RSpec.describe AiChatStore do
  def build_store(**overrides)
    described_class.new(
      {
        provider: "gemini",
        remote_id: "fileSearchStores/test-store",
        display_name: "skyceer-chatbot-test",
        status: "pending"
      }.merge(overrides)
    )
  end

  it "is valid with a provider, remote id, and display name" do
    expect(build_store).to be_valid
  end

  it "rejects an unknown provider" do
    expect(build_store(provider: "other")).not_to be_valid
  end

  it "rejects a duplicate display name for the same provider" do
    build_store.save!

    expect(build_store).not_to be_valid
  end

  it "is stale when the corpus version differs from the manifest version" do
    store = build_store(corpus_version: Ai::Chat::CorpusManifest.version - 1)

    expect(store).to be_stale
  end

  it "is not stale when the corpus version matches" do
    store = build_store(corpus_version: Ai::Chat::CorpusManifest.version)

    expect(store).not_to be_stale
  end
end
