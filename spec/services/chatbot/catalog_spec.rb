# frozen_string_literal: true

require "rails_helper"

RSpec.describe Chatbot::Catalog do
  before do
    Chatbot::Corpus.reset!
    described_class.reset!
  end

  it "builds one entry per screen, FAQ file, and the label map" do
    entries = described_class.entries

    expect(entries.size).to eq(115)
    expect(entries.map(&:id).uniq.size).to eq(entries.size)
    expect(entries.map(&:kind).tally).to eq(page: 94, faq: 20, labels: 1)
  end

  it "exposes the sidebar path and purpose used for routing" do
    entry = described_class.by_id.fetch("authorization-permissions")

    expect(entry.title).to eq("Permissions")
    expect(entry.kind).to eq(:page)
    expect(entry.sidebar_path).to eq("Authorization > Permissions")
    expect(entry.purpose).to include("a role's access is decided")
  end

  it "lists FAQ questions as routing hints" do
    entry = described_class.by_id.fetch("faq-getting-started")

    expect(entry.kind).to eq(:faq)
    expect(entry.questions).to include(
      "What is Skyceer, and what can one company workspace manage?"
    )
  end

  it "renders a compact catalog without file paths or addresses" do
    text = described_class.prompt_text

    expect(text).to include(
      "[page] authorization-permissions | Permissions | Authorization > Permissions",
      "[faq] faq-getting-started",
      "[labels] ui-labels | UI labels"
    )
    expect(text).not_to include("docs/chatbot", "pages/authorization/permissions.md", "http")
  end

  it "fetches known ids in order, drops duplicates and unknown ids, and caps at five" do
    ids = [
      "authorization-permissions",
      "authorization-permissions",
      "not-a-real-page",
      "faq-getting-started"
    ]

    expect(described_class.fetch(ids).map(&:id)).to eq(
      %w[authorization-permissions faq-getting-started]
    )

    capped = described_class.entries.first(6).map(&:id)
    expect(described_class.fetch(capped).size).to eq(described_class::MAX_SELECTED)
  end

  it "summarizes the corpus for the admin page" do
    summary = described_class.summary

    expect(summary).to include(
      files: 119,
      pages: 94,
      faq: 20,
      labels: 1,
      entries: 115
    )
    expect(summary[:version]).to be_a(Integer)
    expect(summary[:catalog_chars]).to be_positive
  end
end
