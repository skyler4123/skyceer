# frozen_string_literal: true

# The internal AI question log: one row per question an employee sends to
# AI Assistant > Chat. Answers are not stored in this version.
class CreateAiChatMessages < ActiveRecord::Migration[8.0]
  def change
    create_table :ai_chat_messages, id: :uuid, default: -> { "uuidv7()" } do |t|
      t.references :company, null: false, foreign_key: true, type: :uuid
      t.references :employee, null: true, foreign_key: { on_delete: :nullify }, type: :uuid
      t.references :reviewed_by, null: true, foreign_key: { to_table: :employees, on_delete: :nullify }, type: :uuid

      t.string :company_name
      t.string :employee_name
      t.uuid :conversation_id, null: false
      t.text :content, null: false
      t.string :content_fingerprint, null: false
      t.string :language, null: false, default: "en"
      t.integer :role, null: false, default: 0
      t.integer :triage_status, null: false, default: 0
      t.jsonb :labels, null: false, default: []
      t.text :notes
      t.datetime :reviewed_at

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

    add_index :ai_chat_messages, [ :company_id, :created_at ]
    add_index :ai_chat_messages, [ :employee_id, :created_at ]
    add_index :ai_chat_messages, [ :triage_status, :created_at ]
    add_index :ai_chat_messages, [ :conversation_id, :created_at ]
    add_index :ai_chat_messages, :created_at
    add_index :ai_chat_messages, :content_fingerprint
    add_index :ai_chat_messages, :labels, using: :gin
  end
end
