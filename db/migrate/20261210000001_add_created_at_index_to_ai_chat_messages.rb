# frozen_string_literal: true

# The admin AI Providers page shows questions today / last 7 days, a
# platform-wide count with no company filter. The existing indexes all lead
# with company_id or employee_id, so add the one this query needs.
class AddCreatedAtIndexToAiChatMessages < ActiveRecord::Migration[8.0]
  def change
    add_index :ai_chat_messages, :created_at
  end
end
