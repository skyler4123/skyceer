# frozen_string_literal: true

require "rails_helper"
require "tmpdir"

RSpec.describe Ai::Chat::CorpusManifest do
  around do |example|
    Dir.mktmpdir do |dir|
      @root = Pathname.new(dir)
      FileUtils.mkdir_p(@root.join("_meta"))
      FileUtils.mkdir_p(@root.join("pages/catalog"))
      FileUtils.mkdir_p(@root.join("pages/ai-assistant"))
      FileUtils.mkdir_p(@root.join("concepts"))
      @root.join("_meta/ingest.yml").write(<<~YAML)
        version: 7
        include:
          - "pages/**/*.md"
          - "concepts/*.md"
        exclude:
          - "README.md"
          - "_meta/**"
      YAML
      @root.join("README.md").write("# Maintainer docs\n")
      @root.join("_meta/skip.md").write("# Not ingested\n")
      @root.join("pages/catalog/products.md").write(<<~MD)
        ---
        id: catalog-products
        title: Products
        group: Catalog
        sidebar_item: Products
        ---

        # Products
      MD
      @root.join("pages/ai-assistant/chat.md").write(<<~MD)
        ---
        id: ai-assistant-chat
        title: Chat
        group: AI Assistant
        sidebar_item: Chat
        ---

        # Chat
      MD
      @root.join("concepts/stock.md").write(<<~MD)
        ---
        id: concept-stock
        title: Stock
        ---

        # Stock
      MD
      example.run
    end
  end

  it "includes every ingested markdown file and excludes _meta and README" do
    paths = described_class.entries(root: @root).map(&:path)

    expect(paths).to eq([
      "concepts/stock.md",
      "pages/ai-assistant/chat.md",
      "pages/catalog/products.md"
    ])
  end

  it "is stable across two calls (same paths, same shas)" do
    first = described_class.entries(root: @root)
    second = described_class.entries(root: @root)

    expect(second.map(&:path)).to eq(first.map(&:path))
    expect(second.map(&:sha256)).to eq(first.map(&:sha256))
  end

  it "derives a sidebar source label from front matter" do
    entry = described_class.entries(root: @root).find { |item| item.path == "pages/catalog/products.md" }

    expect(entry.source_label).to eq("Catalog → Products")
    expect(entry.title).to eq("Products")
  end

  it "falls back to the title when group and sidebar item are absent" do
    entry = described_class.entries(root: @root).find { |item| item.path == "concepts/stock.md" }

    expect(entry.source_label).to eq("Stock")
  end

  it "reads the corpus version from ingest.yml" do
    expect(described_class.version(root: @root)).to eq(7)
  end

  it "raises FileTooLarge for a 1 MB file" do
    @root.join("concepts/large.md").write("x" * (described_class::MAX_BYTES + 1))

    expect { described_class.entries(root: @root) }.to raise_error(
      Ai::Chat::CorpusManifest::FileTooLarge, /large\.md/
    )
  end
end
