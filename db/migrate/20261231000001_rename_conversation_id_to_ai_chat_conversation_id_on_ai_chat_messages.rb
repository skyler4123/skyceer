# frozen_string_literal: true

# Standard naming: the foreign key to ai_chat_conversations is
# ai_chat_conversation_id, so belongs_to/has_many infer it with no
# class_name/foreign_key overrides.
# Pre-release: no backfill; databases are dropped and reseeded.
class RenameConversationIdToAiChatConversationIdOnAiChatMessages < ActiveRecord::Migration[8.0]
  def up
    remove_index :ai_chat_messages, name: "index_ai_chat_messages_on_conversation_id_and_created_at"
    remove_index :ai_chat_messages, name: "idx_ai_chat_messages_on_conversation_and_jti"

    rename_column :ai_chat_messages, :conversation_id, :ai_chat_conversation_id

    add_index :ai_chat_messages, [ :ai_chat_conversation_id, :created_at ],
              name: "idx_ai_chat_messages_on_ai_chat_conversation_and_created_at"
    add_index :ai_chat_messages, [ :ai_chat_conversation_id, :source_token_jti ],
              unique: true, where: "source_token_jti IS NOT NULL",
              name: "idx_ai_chat_messages_on_ai_chat_conversation_and_jti"
  end

  def down
    remove_index :ai_chat_messages, name: "idx_ai_chat_messages_on_ai_chat_conversation_and_jti"
    remove_index :ai_chat_messages, name: "idx_ai_chat_messages_on_ai_chat_conversation_and_created_at"

    rename_column :ai_chat_messages, :ai_chat_conversation_id, :conversation_id

    add_index :ai_chat_messages, [ :conversation_id, :source_token_jti ],
              unique: true, where: "source_token_jti IS NOT NULL", name: "idx_ai_chat_messages_on_conversation_and_jti"
    add_index :ai_chat_messages, [ :conversation_id, :created_at ],
              name: "index_ai_chat_messages_on_conversation_id_and_created_at"
  end
end
