# frozen_string_literal: true

# Triage moved to ai_chat_conversations (see CreateAiChatConversations,
# which backfilled copies). The message row keeps only the question itself.
class DropAiChatMessageTriageColumns < ActiveRecord::Migration[8.0]
  def up
    remove_column :ai_chat_messages, :triage_status
    remove_column :ai_chat_messages, :labels
    remove_column :ai_chat_messages, :notes
    remove_column :ai_chat_messages, :reviewed_by_id
    remove_column :ai_chat_messages, :reviewed_at
  end

  def down
    add_column :ai_chat_messages, :triage_status, :integer, default: 0, null: false
    add_column :ai_chat_messages, :labels, :jsonb, default: [], null: false
    add_column :ai_chat_messages, :notes, :text
    add_column :ai_chat_messages, :reviewed_at, :datetime
    add_reference :ai_chat_messages, :reviewed_by, type: :uuid, foreign_key: { to_table: :employees, on_delete: :nullify }
    add_index :ai_chat_messages, [ :triage_status, :created_at ]
    add_index :ai_chat_messages, :labels, using: :gin
  end
end
