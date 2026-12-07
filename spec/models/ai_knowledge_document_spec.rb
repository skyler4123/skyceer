# frozen_string_literal: true

require "rails_helper"

RSpec.describe AiKnowledgeDocument do
  let(:store) do
    AiChatStore.create!(
      provider: "gemini",
      remote_id: "fileSearchStores/test-store",
      display_name: "skyceer-chatbot-test",
      status: "ready"
    )
  end

  def build_document(**overrides)
    described_class.new(
      {
        ai_chat_store: store,
        file_path: "pages/catalog/products.md",
        sha256: "a" * 64,
        status: "pending"
      }.merge(overrides)
    )
  end

  it "is valid with a store, file path, and checksum" do
    expect(build_document).to be_valid
  end

  it "rejects a duplicate file path in the same store" do
    build_document.save!

    expect(build_document).not_to be_valid
  end

  it "allows the same file path in a different store" do
    build_document.save!
    other = AiChatStore.create!(
      provider: "gemini",
      remote_id: "fileSearchStores/other-store",
      display_name: "other-store",
      status: "ready"
    )

    expect(build_document(ai_chat_store: other)).to be_valid
  end

  it "rejects an unknown status" do
    expect(build_document(status: "unknown")).not_to be_valid
  end
end
