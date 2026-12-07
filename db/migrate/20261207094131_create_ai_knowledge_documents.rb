# frozen_string_literal: true

class CreateAiKnowledgeDocuments < ActiveRecord::Migration[8.1]
  def change
    create_table :ai_knowledge_documents, id: :uuid, default: -> { "uuidv7()" } do |t|
      t.references :ai_chat_store, type: :uuid, null: false, foreign_key: true
      t.string :file_path, null: false
      t.string :sha256, null: false
      t.string :remote_document_id
      t.bigint :byte_size
      t.string :status, null: false, default: "pending"
      t.datetime :synced_at
      t.text :error_message
      t.timestamps
    end
    add_index :ai_knowledge_documents, %i[ai_chat_store_id file_path], unique: true
  end
end
