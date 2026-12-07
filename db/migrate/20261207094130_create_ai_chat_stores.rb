# frozen_string_literal: true

class CreateAiChatStores < ActiveRecord::Migration[8.1]
  def change
    create_table :ai_chat_stores, id: :uuid, default: -> { "uuidv7()" } do |t|
      t.string :provider, null: false
      t.string :remote_id, null: false
      t.string :display_name, null: false
      t.string :embedding_model
      t.string :status, null: false, default: "pending"
      t.integer :corpus_version
      t.integer :documents_count, null: false, default: 0
      t.datetime :last_synced_at
      t.text :error_message
      t.timestamps
    end
    add_index :ai_chat_stores, %i[provider display_name], unique: true
  end
end
