# frozen_string_literal: true

require "rails_helper"

RSpec.describe Chatbot::Corpus do
  before { described_class.reset! }

  it "loads every ingested document and skips meta files and the README" do
    documents = described_class.documents

    expect(documents.size).to eq(119)
    expect(documents.map(&:path)).to include(
      "00-ai-rules.md",
      "04-ui-labels.md",
      "pages/authorization/permissions.md",
      "faq/01_getting_started.md"
    )
    expect(documents.map(&:path)).not_to include("README.md")
    expect(documents.map(&:path)).not_to include("_meta/ingest.yml")
  end

  it "parses front matter, H2 sections, and the page purpose" do
    document = described_class.documents.find { |entry| entry.path == "pages/authorization/permissions.md" }

    expect(document.id).to eq("authorization-permissions")
    expect(document.title).to eq("Permissions")
    expect(document.kind).to eq("sidebar")
    expect(document.group).to eq("Authorization")
    expect(document.sidebar_item).to eq("Permissions")
    expect(document.sections).to include("What is this page for?", "Buttons and destinations")
    expect(document.purpose).to include("a role's access is decided")
    expect(document.body).to start_with("# Permissions")
  end

  it "separates the always-on root docs from the routing catalog" do
    expect(described_class.base_documents.map(&:id)).to contain_exactly(
      "ai-rules", "navigation-map", "glossary", "answer-patterns"
    )
    expect(described_class.catalog_documents.map(&:id)).to include(
      "authorization-permissions", "faq-getting-started", "ui-labels"
    )
  end

  it "reports the manifest version" do
    expect(described_class.version).to be_a(Integer).and be_positive
  end

  it "raises a clear error when the manifest is missing" do
    Dir.mktmpdir do |directory|
      expect { described_class.documents(root: Pathname.new(directory)) }
        .to raise_error(Chatbot::Corpus::Error, /ingest\.yml/)
    end
  end
end
