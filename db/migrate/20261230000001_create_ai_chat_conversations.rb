# frozen_string_literal: true

# Real conversation rows for AI Assistant > Chat. Each browser-generated
# conversation UUID group becomes one conversation (per company+employee);
# triage is copied from the group's latest message here and moved for good
# in the follow-up migration that drops the message triage columns.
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

    add_column :ai_chat_messages, :source_token_jti, :string
    add_index :ai_chat_messages, [ :conversation_id, :source_token_jti ],
              unique: true, where: "source_token_jti IS NOT NULL", name: "idx_ai_chat_messages_on_conversation_and_jti"

    backfill_conversations

    add_foreign_key :ai_chat_messages, :ai_chat_conversations, column: :conversation_id
  end

  def down
    remove_foreign_key :ai_chat_messages, :ai_chat_conversations, column: :conversation_id
    remove_index :ai_chat_messages, name: "idx_ai_chat_messages_on_conversation_and_jti"
    remove_column :ai_chat_messages, :source_token_jti
    drop_table :ai_chat_conversations
  end

  private

  def backfill_conversations
    execute <<~SQL
      CREATE TEMP TABLE ai_chat_conversation_map (
        old_conversation_id uuid NOT NULL,
        company_id uuid NOT NULL,
        employee_id uuid,
        new_conversation_id uuid NOT NULL
      )
    SQL

    execute <<~SQL
      INSERT INTO ai_chat_conversation_map (old_conversation_id, company_id, employee_id, new_conversation_id)
      SELECT conversation_id, company_id, employee_id, uuidv7()
      FROM ai_chat_messages
      GROUP BY conversation_id, company_id, employee_id
    SQL

    execute <<~SQL
      INSERT INTO ai_chat_conversations (
        id, company_id, employee_id, reviewed_by_id, company_name, employee_name,
        language, triage_status, labels, notes, reviewed_at, message_count,
        last_message_at, metadata, created_at, updated_at
      )
      SELECT
        map.new_conversation_id,
        map.company_id,
        map.employee_id,
        latest.reviewed_by_id,
        latest.company_name,
        latest.employee_name,
        COALESCE(NULLIF(latest.language, ''), 'en'),
        latest.triage_status,
        COALESCE((
          SELECT jsonb_agg(label ORDER BY label)
          FROM (
            SELECT DISTINCT jsonb_array_elements_text(m2.labels) AS label
            FROM ai_chat_messages m2
            WHERE m2.conversation_id = map.old_conversation_id
              AND m2.company_id = map.company_id
              AND m2.employee_id IS NOT DISTINCT FROM map.employee_id
            ORDER BY label
            LIMIT 12
          ) labels_subquery
        ), '[]'::jsonb),
        latest.notes,
        latest.reviewed_at,
        agg.message_count,
        agg.max_created_at,
        CASE WHEN latest.metadata ->> 'model' IS NULL THEN '{}'::jsonb
             ELSE jsonb_build_object('model', latest.metadata ->> 'model') END,
        agg.min_created_at,
        agg.max_created_at
      FROM ai_chat_conversation_map map
      JOIN (
        SELECT conversation_id, company_id, employee_id, COUNT(*) AS message_count,
               MIN(created_at) AS min_created_at, MAX(created_at) AS max_created_at
        FROM ai_chat_messages
        GROUP BY conversation_id, company_id, employee_id
      ) agg
        ON agg.conversation_id = map.old_conversation_id
        AND agg.company_id = map.company_id
        AND agg.employee_id IS NOT DISTINCT FROM map.employee_id
      JOIN LATERAL (
        SELECT *
        FROM ai_chat_messages m
        WHERE m.conversation_id = map.old_conversation_id
          AND m.company_id = map.company_id
          AND m.employee_id IS NOT DISTINCT FROM map.employee_id
        ORDER BY m.created_at DESC, m.id DESC
        LIMIT 1
      ) latest ON true
    SQL

    execute <<~SQL
      UPDATE ai_chat_messages m
      SET conversation_id = map.new_conversation_id
      FROM ai_chat_conversation_map map
      WHERE m.conversation_id = map.old_conversation_id
        AND m.company_id = map.company_id
        AND m.employee_id IS NOT DISTINCT FROM map.employee_id
    SQL

    execute "DROP TABLE ai_chat_conversation_map"
  end
end
