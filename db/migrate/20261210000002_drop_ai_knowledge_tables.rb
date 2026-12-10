# frozen_string_literal: true

# Leftovers from the reverted provider-managed File Search design. Nothing
# references them: no model, no code, no job. The chat corpus is local to the Go
# streamer and there is no provider-side store. Dropping them is deliberate and
# irreversible; recreate from git history if that design returns.
class DropAiKnowledgeTables < ActiveRecord::Migration[8.0]
  def up
    drop_table :ai_knowledge_documents
    drop_table :ai_chat_stores
  end

  def down
    raise ActiveRecord::IrreversibleMigration, "The File Search tables are intentionally gone."
  end
end
