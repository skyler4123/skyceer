# frozen_string_literal: true

require "rails_helper"

RSpec.describe Chatbot::Prompt do
  let(:messages) { [ { role: "user", content: "How do I turn on a policy?" } ] }

  before do
    Chatbot::Corpus.reset!
    Chatbot::Catalog.reset!
  end

  def select(*ids)
    allow(Chatbot::Selector).to receive(:call).and_return(ids)
  end

  it "always includes the assistant rules, navigation map, glossary, and answer patterns" do
    text = described_class.build(messages: [])

    expect(text).to include(
      "You are a read-only product guide",
      "# Navigation map",
      "# Glossary",
      "# Answer patterns"
    )
    expect(text).to include("Open **Inventory** → **Stocks**.")
  end

  it "does not call the selector when there is no user message" do
    expect(Chatbot::Selector).not_to receive(:call)

    described_class.build(messages: [ { role: "assistant", content: "Hello" } ])
  end

  it "keeps the recording notice and hides file paths and addresses" do
    text = described_class.build(messages: [])

    expect(text).to include("questions are recorded", "answers are not stored")
    expect(text).not_to include("docs/chatbot", "pages/authorization/permissions.md", "http")
  end

  it "adds the selected pages with a human title and sidebar path" do
    select("authorization-permissions")
    text = described_class.build(messages: messages)

    expect(text).to include(
      "Documentation: Permissions (Authorization > Permissions)",
      "This is where a role's access is decided"
    )
    expect(text).not_to include("pages/authorization/permissions.md")
  end

  it "includes the label dictionary only when it is selected" do
    select
    expect(described_class.build(messages: messages)).not_to include(
      "The official English to Vietnamese labels"
    )

    select("ui-labels")
    expect(described_class.build(messages: messages)).to include(
      "The official English to Vietnamese labels"
    )
  end

  it "tells the model not to guess when no page matched" do
    select
    text = described_class.build(messages: messages)

    expect(text).to include("No product page was selected")
    expect(text).to include("Help Center")
  end

  it "shortens an oversized prompt instead of sending all of it" do
    stub_const("Chatbot::Prompt::MAX_CHARS", 4_000)
    select("ui-labels")

    text = described_class.build(messages: messages)

    expect(text.length).to be <= 4_000
    expect(text).to include("Context shortened")
  end

  it "falls back to the identity prompt when the corpus cannot be read" do
    allow(Chatbot::Corpus).to receive(:base_documents).and_raise(
      Chatbot::Corpus::Error, "missing"
    )

    expect(described_class.build(messages: messages)).to eq(described_class::IDENTITY_PROMPT)
  end
end
