# frozen_string_literal: true

require "rails_helper"

RSpec.describe Ai::GeminiService, :webmock, type: :service do
  let(:api_key) { "test-gemini-key" }
  let(:service) { described_class.new(api_key: api_key) }
  let(:base_url) { GEMINI_API_BASE_URL }
  let(:models_url) { "#{base_url}/models" }
  let(:generate_url) { "#{base_url}/models/gemini-4-hydrogen:generateContent" }

  def json_response(body, status: 200)
    { status: status, body: body.to_json, headers: { "Content-Type" => "application/json" } }
  end

  def parsed_body(request)
    JSON.parse(request.body)
  end

  let(:models_body) do
    {
      "models" => [
        {
          "name" => "models/gemini-4-hydrogen",
          "displayName" => "Gemini 4 Hydrogen",
          "inputTokenLimit" => 1_048_576,
          "outputTokenLimit" => 65_536,
          "supportedGenerationMethods" => %w[generateContent countTokens]
        },
        {
          "name" => "models/gemini-embedding-2",
          "displayName" => "Gemini Embedding 2",
          "inputTokenLimit" => 2_048,
          "outputTokenLimit" => 1,
          "supportedGenerationMethods" => %w[embedContent]
        },
        {
          "name" => "models/gemini-3.8-flash",
          "displayName" => "Gemini 3.8 Flash",
          "inputTokenLimit" => 1_048_576,
          "outputTokenLimit" => 65_536,
          "supportedGenerationMethods" => %w[generateContent]
        }
      ]
    }
  end

  let(:generate_body) do
    {
      "candidates" => [
        {
          "content" => { "parts" => [ { "text" => "Hello from Gemini" } ] },
          "finishReason" => "STOP"
        }
      ],
      "usageMetadata" => {
        "promptTokenCount" => 12,
        "candidatesTokenCount" => 7,
        "totalTokenCount" => 19
      }
    }
  end

  def stub_models(body = models_body)
    stub_request(:get, models_url)
      .with(
        query: { "pageSize" => "1000" },
        headers: { "X-Goog-Api-Key" => api_key }
      )
      .to_return(json_response(body))
  end

  describe "#configured?" do
    it "is true when a key is available" do
      expect(service.configured?).to be(true)
    end

    it "is false when no key is configured" do
      stub_const("GEMINI_API_KEY", nil)

      expect(described_class.new.configured?).to be(false)
    end
  end

  describe "#mine" do
    it "reports the key fingerprint and the chat-capable models" do
      stub_models

      result = service.mine

      expect(result).to include(
        key: :gemini,
        label: "Gemini",
        configured: true,
        valid: true,
        default_model: "gemini-4-hydrogen",
        default_model_available: true
      )
      expect(result[:key_fingerprint]).to match(/\A[0-9a-f]{8}\z/)
      expect(result[:checked_at]).to be_a(Time)
      expect(result[:models].map { |model| model[:id] }).to eq(%w[gemini-3.8-flash gemini-4-hydrogen])
      expect(result[:models].first).to include(
        name: "Gemini 3.8 Flash",
        input_token_limit: 1_048_576,
        output_token_limit: 65_536
      )
      expect(result.to_json).not_to include(api_key)
    end

    it "follows nextPageToken" do
      stub_request(:get, models_url)
        .with(query: { "pageSize" => "1000" }, headers: { "X-Goog-Api-Key" => api_key })
        .to_return(json_response(
          {
            "models" => [ models_body["models"].first ],
            "nextPageToken" => "page-2"
          }
        ))
      stub_request(:get, models_url)
        .with(
          query: { "pageSize" => "1000", "pageToken" => "page-2" },
          headers: { "X-Goog-Api-Key" => api_key }
        )
        .to_return(json_response({ "models" => [ models_body["models"].last ] }))

      result = service.mine

      expect(result[:models].map { |model| model[:id] }).to eq(%w[gemini-3.8-flash gemini-4-hydrogen])
    end

    it "reports a rejected key without raising" do
      stub_request(:get, models_url)
        .with(query: { "pageSize" => "1000" }, headers: { "X-Goog-Api-Key" => api_key })
        .to_return(json_response(
          { "error" => { "code" => 400, "message" => "API key not valid. Please pass a valid API key." } },
          status: 400
        ))

      result = service.mine

      expect(result).to include(configured: true, valid: false, models: [])
      expect(result[:message]).to include("API key not valid")
      expect(result[:checked_at]).to be_a(Time)
    end

    it "reports a missing key without making a request" do
      stub_const("GEMINI_API_KEY", nil)
      request_stub = stub_request(:get, models_url).to_return(json_response(models_body))

      result = described_class.new.mine

      expect(result).to include(
        configured: false,
        valid: nil,
        key_fingerprint: nil,
        models: [],
        message: "No API key is configured."
      )
      expect(request_stub).not_to have_been_made
    end

    it "is available as a class method" do
      stub_const("GEMINI_API_KEY", api_key)
      stub_models

      expect(described_class.mine).to include(configured: true, valid: true)
    end

    it "ignores malformed model entries" do
      stub_request(:get, models_url)
        .with(query: { "pageSize" => "1000" }, headers: { "X-Goog-Api-Key" => api_key })
        .to_return(json_response({ "models" => [ [ "bad" ], models_body["models"].first ] }))

      result = service.mine

      expect(result[:valid]).to be(true)
      expect(result[:models].map { |model| model[:id] }).to eq(%w[gemini-4-hydrogen])
    end
  end

  describe "file search" do
    let(:store_name) { "fileSearchStores/test-store" }
    let(:upload_url) { "https://generativelanguage.googleapis.com/upload/v1beta/files" }
    let(:upload_session) { "https://upload.example/session-1" }

    it "creates a file search store" do
      request_stub = stub_request(:post, "#{base_url}/fileSearchStores")
        .with(
          headers: { "X-Goog-Api-Key" => api_key },
          body: {
            "displayName" => "skyceer-chatbot-test",
            "embeddingModel" => "models/gemini-embedding-001"
          }
        )
        .to_return(json_response({
          name: store_name,
          displayName: "skyceer-chatbot-test",
          embeddingModel: "models/gemini-embedding-001"
        }))

      expect(
        service.create_file_search_store(
          display_name: "skyceer-chatbot-test",
          embedding_model: "models/gemini-embedding-001"
        )
      ).to eq(
        name: store_name,
        display_name: "skyceer-chatbot-test",
        embedding_model: "models/gemini-embedding-001"
      )
      expect(request_stub).to have_been_made.once
    end

    it "finds a store by display name" do
      stub_request(:get, "#{base_url}/fileSearchStores")
        .with(query: { "pageSize" => "1000" }, headers: { "X-Goog-Api-Key" => api_key })
        .to_return(json_response({
          "fileSearchStores" => [
            { "name" => store_name, "displayName" => "skyceer-chatbot-test" },
            { "name" => "fileSearchStores/other", "displayName" => "other" }
          ]
        }))

      expect(service.find_file_search_store(display_name: "skyceer-chatbot-test")).to include(
        name: store_name,
        display_name: "skyceer-chatbot-test"
      )
    end

    it "returns nil when no store matches" do
      stub_request(:get, "#{base_url}/fileSearchStores")
        .with(query: { "pageSize" => "1000" }, headers: { "X-Goog-Api-Key" => api_key })
        .to_return(json_response({ "fileSearchStores" => [] }))

      expect(service.find_file_search_store(display_name: "missing")).to be_nil
    end

    it "uploads a file with its display name through the resumable API" do
      start_stub = stub_request(:post, upload_url)
        .with(
          headers: { "X-Goog-Api-Key" => api_key, "X-Goog-Upload-Command" => "start" },
          body: { "file" => { "displayName" => "Catalog → Products" } }.to_json
        )
        .to_return(
          status: 200,
          headers: { "x-goog-upload-url" => upload_session },
          body: "{}"
        )
      finish_stub = stub_request(:post, upload_session)
        .with(
          headers: {
            "X-Goog-Upload-Command" => "upload, finalize",
            "X-Goog-Upload-Offset" => "0"
          },
          body: "hello"
        )
        .to_return(json_response({ file: { name: "files/abc", displayName: "Catalog → Products" } }))

      expect(
        service.upload_file(
          io: StringIO.new("hello"),
          mime_type: "text/markdown",
          display_name: "Catalog → Products"
        )
      ).to eq("files/abc")
      expect(start_stub).to have_been_made.once
      expect(finish_stub).to have_been_made.once
    end

    it "imports a file into the store with metadata and chunking" do
      request_stub = stub_request(:post, "#{base_url}/#{store_name}:importFile")
        .with(
          headers: { "X-Goog-Api-Key" => api_key },
          body: {
            "fileName" => "files/abc",
            "customMetadata" => [
              { "key" => "file_path", "stringValue" => "pages/catalog/products.md" },
              { "key" => "sha256", "stringValue" => "a" * 64 },
              { "key" => "source_label", "stringValue" => "Catalog → Products" }
            ],
            "chunkingConfig" => {
              "whiteSpaceConfig" => { "maxTokensPerChunk" => 400, "maxOverlapTokens" => 40 }
            }
          }
        )
        .to_return(json_response({ name: "operations/123", done: false }))

      expect(
        service.import_file(
          store_name: store_name,
          file_name: "files/abc",
          custom_metadata: [
            { key: "file_path", stringValue: "pages/catalog/products.md" },
            { key: "sha256", stringValue: "a" * 64 },
            { key: "source_label", stringValue: "Catalog → Products" }
          ]
        )
      ).to include(name: "operations/123", done: false)
      expect(request_stub).to have_been_made.once
    end

    it "polls an operation until it is done" do
      stub_request(:get, "#{base_url}/operations/123")
        .with(headers: { "X-Goog-Api-Key" => api_key })
        .to_return(json_response({ name: "operations/123", done: false }))
      done_stub = stub_request(:get, "#{base_url}/operations/123")
        .with(headers: { "X-Goog-Api-Key" => api_key })
        .to_return(json_response({
          name: "operations/123",
          done: true,
          response: { documentName: "#{store_name}/documents/doc-1" }
        }))

      result = service.poll_operation(operation_name: "operations/123", interval: 0, max_attempts: 3)

      expect(result).to include(done: true)
      expect(done_stub).to have_been_made.once
    end

    it "lists documents across pages" do
      stub_request(:get, "#{base_url}/#{store_name}/documents")
        .with(query: { "pageSize" => "100" }, headers: { "X-Goog-Api-Key" => api_key })
        .to_return(json_response({
          "documents" => [
            {
              "name" => "#{store_name}/documents/doc-1",
              "displayName" => "Catalog → Products",
              "customMetadata" => [
                { "key" => "file_path", "stringValue" => "pages/catalog/products.md" }
              ]
            }
          ],
          "nextPageToken" => "page-2"
        }))
      stub_request(:get, "#{base_url}/#{store_name}/documents")
        .with(
          query: { "pageSize" => "100", "pageToken" => "page-2" },
          headers: { "X-Goog-Api-Key" => api_key }
        )
        .to_return(json_response({
          "documents" => [
            {
              "name" => "#{store_name}/documents/doc-2",
              "displayName" => "AI Assistant → Chat",
              "customMetadata" => [
                { "key" => "file_path", "stringValue" => "pages/ai-assistant/chat.md" }
              ]
            }
          ]
        }))

      documents = service.list_documents(store_name: store_name)

      expect(documents.map { |doc| doc[:file_path] }).to eq(
        %w[pages/catalog/products.md pages/ai-assistant/chat.md]
      )
      expect(documents.first).to include(
        name: "#{store_name}/documents/doc-1",
        display_name: "Catalog → Products"
      )
    end

    it "tolerates a 404 when deleting a document or uploaded file" do
      stub_request(:delete, "#{base_url}/#{store_name}/documents/doc-1")
        .with(query: { "force" => "true" }, headers: { "X-Goog-Api-Key" => api_key })
        .to_return(json_response({ error: { message: "not found" } }, status: 404))
      stub_request(:delete, "#{base_url}/files/abc")
        .with(headers: { "X-Goog-Api-Key" => api_key })
        .to_return(json_response({ error: { message: "not found" } }, status: 404))

      expect { service.delete_document(document_name: "#{store_name}/documents/doc-1") }.not_to raise_error
      expect { service.delete_file(file_name: "files/abc") }.not_to raise_error
    end

    it "maps a rate limit without leaking the key" do
      stub_request(:get, "#{base_url}/#{store_name}/documents")
        .with(query: { "pageSize" => "100" }, headers: { "X-Goog-Api-Key" => api_key })
        .to_return(json_response(
          { error: { message: "Quota exceeded for #{api_key}" } },
          status: 429
        ))

      expect { service.list_documents(store_name: store_name) }.to raise_error(Ai::Error) do |error|
        expect(error.code).to eq(:rate_limited)
        expect(error.message).not_to include(api_key)
      end
    end
  end

  describe "#call" do
    it "sends normalized contents and returns text and usage" do
      request_stub = stub_request(:post, generate_url)
        .with(headers: { "X-Goog-Api-Key" => api_key })
        .to_return(json_response(generate_body))

      result = service.call(
        messages: [
          { role: "user", content: "Hi" },
          { role: "assistant", content: "Hello" },
          { role: "user", content: "How are you?" }
        ],
        system: "Be brief",
        temperature: 0.2,
        max_output_tokens: 256
      )

      expect(result).to eq(
        provider: :gemini,
        model: "gemini-4-hydrogen",
        text: "Hello from Gemini",
        finish_reason: "STOP",
        usage: { input_tokens: 12, output_tokens: 7, total_tokens: 19 }
      )
      expect(request_stub).to have_been_made.once
      expect(WebMock).to(have_requested(:post, generate_url).with do |request|
        body = parsed_body(request)
        body == {
          "contents" => [
            { "role" => "user", "parts" => [ { "text" => "Hi" } ] },
            { "role" => "model", "parts" => [ { "text" => "Hello" } ] },
            { "role" => "user", "parts" => [ { "text" => "How are you?" } ] }
          ],
          "systemInstruction" => { "parts" => [ { "text" => "Be brief" } ] },
          "generationConfig" => { "temperature" => 0.2, "maxOutputTokens" => 256 }
        }
      end)
    end

    it "uses a per-call model" do
      model_url = "#{base_url}/models/gemini-3.8-flash:generateContent"
      stub_request(:post, model_url).to_return(json_response(generate_body))

      result = service.call(messages: [ { role: "user", content: "Hi" } ], model: "gemini-3.8-flash")

      expect(result[:model]).to eq("gemini-3.8-flash")
      expect(a_request(:post, model_url)).to have_been_made.once
    end

    it "skips thought parts" do
      body = generate_body.merge(
        "candidates" => [
          {
            "content" => {
              "parts" => [
                { "text" => "internal reasoning", "thought" => true },
                { "text" => "visible answer" }
              ]
            },
            "finishReason" => "STOP"
          }
        ]
      )
      stub_request(:post, generate_url).to_return(json_response(body))

      expect(service.call(messages: [ { role: "user", content: "Hi" } ])[:text]).to eq("visible answer")
    end

    it "raises when the key is missing" do
      stub_const("GEMINI_API_KEY", nil)
      request_stub = stub_request(:post, generate_url).to_return(json_response(generate_body))

      expect {
        described_class.new.call(messages: [ { role: "user", content: "Hi" } ])
      }.to raise_error(Ai::Error) { |error| expect(error.code).to eq(:not_configured) }
      expect(request_stub).not_to have_been_made
    end

    it "raises a mapped error on a provider failure" do
      stub_request(:post, generate_url)
        .to_return(json_response({ "error" => { "message" => "Quota exceeded" } }, status: 429))

      expect {
        service.call(messages: [ { role: "user", content: "Hi" } ])
      }.to raise_error(Ai::Error) do |error|
        expect(error.status).to eq(429)
        expect(error.code).to eq(:rate_limited)
        expect(error.message).to include("Quota exceeded")
      end
    end

    it "redacts the key from provider errors" do
      stub_request(:post, generate_url)
        .to_return(json_response({ "error" => { "message" => "Bad key #{api_key}" } }, status: 401))

      expect {
        service.call(messages: [ { role: "user", content: "Hi" } ])
      }.to raise_error(Ai::Error) do |error|
        expect(error.message).not_to include(api_key)
        expect(error.message).to include("[REDACTED]")
      end
    end

    it "raises when the connection times out" do
      stub_request(:post, generate_url).to_timeout

      expect {
        service.call(messages: [ { role: "user", content: "Hi" } ])
      }.to raise_error(Ai::Error) { |error| expect(error.code).to eq(:connection_failed) }
    end

    it "raises when the prompt is blocked" do
      stub_request(:post, generate_url).to_return(
        json_response({ "promptFeedback" => { "blockReason" => "SAFETY" } })
      )

      expect {
        service.call(messages: [ { role: "user", content: "Hi" } ])
      }.to raise_error(Ai::Error) { |error| expect(error.message).to include("blocked") }
    end

    it "raises when no text is returned" do
      stub_request(:post, generate_url).to_return(
        json_response({ "candidates" => [ { "content" => { "parts" => [] }, "finishReason" => "SAFETY" } ] })
      )

      expect {
        service.call(messages: [ { role: "user", content: "Hi" } ])
      }.to raise_error(Ai::Error) { |error| expect(error.message).to include("no text") }
    end

    it "rejects a malformed messages payload" do
      expect {
        service.call(messages: [ "hello" ])
      }.to raise_error(Ai::Error) { |error| expect(error.code).to eq(:invalid_message) }
    end

    it "falls back to the HTTP status when the error body is malformed" do
      stub_request(:post, generate_url).to_return(
        status: 500,
        body: { "error" => "boom" }.to_json,
        headers: { "Content-Type" => "application/json" }
      )

      expect {
        service.call(messages: [ { role: "user", content: "Hi" } ])
      }.to raise_error(Ai::Error) { |error| expect(error.message).to include("HTTP 500") }
    end

    it "raises an Ai::Error when the success body has a malformed shape" do
      stub_request(:post, generate_url).to_return(
        json_response({ "candidates" => "not-a-list", "promptFeedback" => "nope" })
      )

      expect {
        service.call(messages: [ { role: "user", content: "Hi" } ])
      }.to raise_error(Ai::Error) { |error| expect(error.code).to eq(:empty_response) }
    end
  end
end
