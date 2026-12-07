# frozen_string_literal: true

module Ai
  module Chat
    # Reconciles docs/chatbot with the provider-managed File Search store.
    # Uploads new/changed files, deletes orphans, and records per-file state.
    class SyncService
      Result = Struct.new(
        :uploaded, :deleted, :skipped, :failed, :errors,
        keyword_init: true
      )

      def initialize(provider: AI_CHAT_PROVIDER, root: Rails.root.join("docs/chatbot"), gemini: Ai::GeminiService.new)
        @provider = provider
        @root = root
        @gemini = gemini
      end

      def call
        manifest = CorpusManifest.entries(root: @root)
        store = find_or_initialize_store
        if store.persisted? && store.status == "syncing" && store.updated_at > 15.minutes.ago
          return Result.new(uploaded: 0, deleted: 0, skipped: 0, failed: 0, errors: [ "Sync already running." ])
        end

        remote_store = create_or_find_remote_store
        store.remote_id = remote_store[:name]
        store.embedding_model = remote_store[:embedding_model]
        store.status = "syncing"
        store.error_message = nil
        store.save!

        remote_documents = @gemini.list_documents(store_name: store.remote_id)
        remote_by_path = remote_documents.index_by { |document| document[:file_path] }.compact
        counts = { uploaded: 0, deleted: 0, skipped: 0, failed: 0, errors: [] }

        manifest.each do |entry|
          remote = remote_by_path[entry.path]
          if remote && remote_sha(remote) == entry.sha256
            upsert_document(store, entry, remote[:name], "synced")
            counts[:skipped] += 1
            remote_by_path.delete(entry.path)
            store.touch
            next
          end

          sync_entry(store, entry, remote, remote_by_path, counts)
          store.touch
        end

        remote_by_path.each_value do |document|
          @gemini.delete_document(document_name: document[:name])
          AiKnowledgeDocument.find_by(ai_chat_store: store, file_path: document[:file_path])&.destroy
          counts[:deleted] += 1
        end

        finish_store(store, counts)
        Result.new(**counts)
      rescue Ai::Error => error
        store&.update(status: "failed", error_message: error.message)
        Result.new(uploaded: 0, deleted: 0, skipped: 0, failed: 1, errors: [ error.message ])
      end

      private

      def find_or_initialize_store
        AiChatStore.find_or_initialize_by(
          provider: @provider,
          display_name: AI_CHAT_STORE_DISPLAY_NAME
        )
      end

      def create_or_find_remote_store
        @gemini.create_or_find_file_search_store(
          display_name: AI_CHAT_STORE_DISPLAY_NAME,
          embedding_model: AI_CHAT_EMBEDDING_MODEL
        )
      end

      def sync_entry(store, entry, remote, remote_by_path, counts)
        uploaded_file = nil
        begin
          File.open(entry.absolute_path, "rb") do |io|
            uploaded_file = @gemini.upload_file(
              io: io,
              mime_type: "text/markdown",
              display_name: entry.source_label
            )
          end
          operation = @gemini.import_file(
            store_name: store.remote_id,
            file_name: uploaded_file,
            custom_metadata: metadata_for(entry)
          )
          operation = @gemini.poll_operation(operation_name: operation[:name]) unless operation[:done]
          document_name = operation.dig(:response, "documentName") ||
            operation.dig(:response, :documentName)
          raise Ai::Error.new("Import finished without a document.", provider: :gemini, code: :invalid_response) if document_name.blank?

          upsert_document(store, entry, document_name, "synced")
          if remote && remote[:name] != document_name
            @gemini.delete_document(document_name: remote[:name])
            counts[:deleted] += 1
          end
          remote_by_path.delete(entry.path)
          counts[:uploaded] += 1
        rescue StandardError => error
          counts[:failed] += 1
          counts[:errors] << error.message
          upsert_document(
            store, entry, remote && remote[:name], "failed", error_message: error.message
          )
        ensure
          @gemini.delete_file(file_name: uploaded_file) if uploaded_file.present?
          sleep(AI_CHAT_SYNC_INTERVAL_SECONDS) if AI_CHAT_SYNC_INTERVAL_SECONDS.positive?
        end
      end

      def finish_store(store, counts)
        documents_count = @gemini.list_documents(store_name: store.remote_id).size
        status = counts[:failed].zero? ? "ready" : "failed"
        store.update!(
          status: status,
          documents_count: documents_count,
          corpus_version: (status == "ready" ? CorpusManifest.version(root: @root) : store.corpus_version),
          last_synced_at: (status == "ready" ? Time.current : store.last_synced_at),
          error_message: counts[:errors].first
        )
      end

      def upsert_document(store, entry, remote_document_id, status, error_message: nil)
        document = AiKnowledgeDocument.find_or_initialize_by(
          ai_chat_store: store,
          file_path: entry.path
        )
        document.update!(
          sha256: entry.sha256,
          byte_size: entry.byte_size,
          remote_document_id: remote_document_id,
          status: status,
          synced_at: (status == "synced" ? Time.current : document.synced_at),
          error_message: error_message
        )
      end

      def metadata_for(entry)
        [
          { key: "file_path", stringValue: entry.path },
          { key: "sha256", stringValue: entry.sha256 },
          { key: "source_label", stringValue: entry.source_label }
        ]
      end

      def remote_sha(remote)
        remote.dig(:custom_metadata, "sha256")
      end
    end
  end
end
