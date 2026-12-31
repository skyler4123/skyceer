# frozen_string_literal: true

# Real conversation rows for AI Assistant > Chat. Triage lives here;
# ai_chat_messages keeps only the question itself.
# Pre-release: no backfill; databases are dropped and reseeded.
class CreateAiChatConversations < ActiveRecord::Migration[8.0]
  def up
    create_table :ai_chat_conversations, id: :uuid, default: -> { "uuidv7()" } do |t|
      t.references :company, null: false, foreign_key: true, type: :uuid
      t.references :employee, null: true, foreign_key: { on_delete: :nullify }, type: :uuid
      t.references :reviewed_by, null: true, foreign_key: { to_table: :employees, on_delete: :nullify }, type: :uuid

      t.string :company_name
      t.string :employee_name
      t.string :language, null: false, default: "en"
      t.integer :triage_status, null: false, default: 0
      t.jsonb :labels, null: false, default: []
      t.text :notes
      t.datetime :reviewed_at
      t.integer :message_count, null: false, default: 0
      t.datetime :last_message_at

      # --- System Fields ---
      t.integer :lifecycle_status
      t.integer :workflow_status
      t.integer :business_type
      t.datetime :expiration_date
      t.jsonb :metadata, default: {}
      t.datetime :discarded_at, index: true
      t.string :permission_resource_name

      t.timestamps
    end

    add_index :ai_chat_conversations, [ :company_id, :created_at ]
    add_index :ai_chat_conversations, [ :employee_id, :created_at ]
    add_index :ai_chat_conversations, [ :triage_status, :created_at ]
    add_index :ai_chat_conversations, :last_message_at
    add_index :ai_chat_conversations, :labels, using: :gin

    # ai_chat_conversation_id is declared in create_ai_chat_messages; the FK
    # can only be added here, once this table exists.
    add_foreign_key :ai_chat_messages, :ai_chat_conversations, column: :ai_chat_conversation_id
  end

  def down
    remove_foreign_key :ai_chat_messages, :ai_chat_conversations, column: :ai_chat_conversation_id
    drop_table :ai_chat_conversations
  end
end
