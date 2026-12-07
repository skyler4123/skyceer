# frozen_string_literal: true

require "rails_helper"
require "tmpdir"

RSpec.describe Ai::Chat::SyncService do
  around do |example|
    Dir.mktmpdir do |dir|
      @root = Pathname.new(dir)
      FileUtils.mkdir_p(@root.join("_meta"))
      FileUtils.mkdir_p(@root.join("pages"))
      @root.join("_meta/ingest.yml").write(<<~YAML)
        version: 1
        include:
          - "pages/*.md"
      YAML
      3.times do |index|
        write_page(index)
      end
      example.run
    end
  end

  let(:remote_docs) { [] }
  let(:uploads) { [] }
  let(:imported_paths) { [] }
  let(:failure_path) { nil }
  let(:gemini) do
    docs = remote_docs
    uploaded = uploads
    paths = imported_paths
    failing = failure_path

    instance_double(Ai::GeminiService).tap do |double|
      allow(double).to receive(:create_or_find_file_search_store).and_return(
        name: "fileSearchStores/test-store",
        display_name: "test-store",
        embedding_model: "models/gemini-embedding-001"
      )
      allow(double).to receive(:list_documents) { docs.map(&:dup) }
      allow(double).to receive(:upload_file) do |io:, mime_type:, display_name:|
        expect(mime_type).to eq("text/markdown")
        expect(display_name).to be_present
        uploaded << io.read
        "files/upload-#{uploaded.size}"
      end
      allow(double).to receive(:import_file) do |store_name:, file_name:, custom_metadata:|
        metadata = custom_metadata.to_h { |entry| [ entry[:key] || entry["key"], entry[:stringValue] || entry["stringValue"] ] }
        path = metadata.fetch("file_path")
        paths << path
        if failing && path == failing
          raise Ai::Error.new("import failed", provider: :gemini, code: :request_failed)
        end

        document_name = "fileSearchStores/test-store/documents/doc-#{paths.size}"
        docs << {
          name: document_name,
          display_name: metadata["source_label"],
          custom_metadata: metadata,
          file_path: path
        }
        { name: "operations/#{paths.size}", done: true, response: { "documentName" => document_name } }
      end
      allow(double).to receive(:delete_document) do |document_name:|
        docs.reject! { |doc| doc[:name] == document_name }
      end
      allow(double).to receive(:delete_file)
    end
  end

  def write_page(index, body: "Body #{index}")
    @root.join("pages/page-#{index}.md").write(<<~MD)
      ---
      id: page-#{index}
      title: Page #{index}
      group: Catalog
      sidebar_item: Page #{index}
      ---

      #{body}
    MD
  end

  def service
    described_class.new(
      provider: "gemini",
      root: @root,
      gemini: gemini
    )
  end

  def store
    AiChatStore.find_by!(provider: "gemini", display_name: AI_CHAT_STORE_DISPLAY_NAME)
  end

  before do
    stub_const("AI_CHAT_SYNC_INTERVAL_SECONDS", 0)
    AiKnowledgeDocument.delete_all
    AiChatStore.delete_all
  end

  it "uploads every file on the first run and marks the store ready" do
    result = service.call

    expect(result.uploaded).to eq(3)
    expect(result.skipped).to eq(0)
    expect(result.deleted).to eq(0)
    expect(result.failed).to eq(0)
    expect(remote_docs.size).to eq(3)
    expect(store.status).to eq("ready")
    expect(store.documents_count).to eq(3)
    expect(store.corpus_version).to eq(1)
    expect(AiKnowledgeDocument.count).to eq(3)
  end

  it "skips unchanged files on a second run" do
    service.call
    uploads.clear
    imported_paths.clear

    result = service.call

    expect(result.uploaded).to eq(0)
    expect(result.skipped).to eq(3)
    expect(uploads).to be_empty
    expect(AiKnowledgeDocument.count).to eq(3)
  end

  it "replaces the remote document when a file changes" do
    service.call
    old_name = remote_docs.find { |doc| doc[:file_path] == "pages/page-0.md" }[:name]
    write_page(0, body: "Changed body")

    result = service.call

    expect(result.uploaded).to eq(1)
    expect(result.deleted).to eq(1)
    expect(remote_docs.map { |doc| doc[:file_path] }).to contain_exactly(
      "pages/page-0.md", "pages/page-1.md", "pages/page-2.md"
    )
    expect(remote_docs.find { |doc| doc[:file_path] == "pages/page-0.md" }[:name]).not_to eq(old_name)
    expect(AiKnowledgeDocument.find_by(file_path: "pages/page-0.md").sha256).to eq(
      Digest::SHA256.file(@root.join("pages/page-0.md")).hexdigest
    )
  end

  it "deletes remote documents for files removed from the manifest" do
    service.call
    FileUtils.rm(@root.join("pages/page-1.md"))

    result = service.call

    expect(result.deleted).to eq(1)
    expect(remote_docs.map { |doc| doc[:file_path] }).to contain_exactly(
      "pages/page-0.md", "pages/page-2.md"
    )
    expect(AiKnowledgeDocument.count).to eq(2)
    expect(AiKnowledgeDocument.exists?(file_path: "pages/page-1.md")).to be(false)
  end

  it "continues after a single import failure and marks the store failed" do
    allow(self).to receive(:failure_path).and_return("pages/page-1.md")

    result = service.call

    expect(result.uploaded).to eq(2)
    expect(result.failed).to eq(1)
    expect(remote_docs.size).to eq(2)
    expect(store.status).to eq("failed")
    expect(store.error_message).to include("import failed")
    expect(AiKnowledgeDocument.find_by(file_path: "pages/page-1.md").status).to eq("failed")
    expect(AiKnowledgeDocument.find_by(file_path: "pages/page-0.md").status).to eq("synced")
  end

  it "reconciles a remote document whose checksum matches even when the DB row is missing" do
    entry = Ai::Chat::CorpusManifest.entries(root: @root).first
    AiChatStore.create!(
      provider: "gemini",
      remote_id: "fileSearchStores/test-store",
      display_name: AI_CHAT_STORE_DISPLAY_NAME,
      status: "ready"
    )
    remote_docs << {
      name: "fileSearchStores/test-store/documents/remote-only",
      display_name: entry.source_label,
      custom_metadata: { "file_path" => entry.path, "sha256" => entry.sha256 },
      file_path: entry.path
    }

    result = service.call

    expect(result.skipped).to eq(1)
    expect(result.uploaded).to eq(2)
    expect(AiKnowledgeDocument.find_by(file_path: entry.path).remote_document_id).to eq(
      "fileSearchStores/test-store/documents/remote-only"
    )
  end
end
