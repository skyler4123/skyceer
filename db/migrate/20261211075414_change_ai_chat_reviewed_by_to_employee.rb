# frozen_string_literal: true

# Chat belongs to the company: the staff reviewer of an AI question is now
# the reviewer's system_employee (an Employee row in the system company),
# not their login User. The app is not released yet and dev DBs are rebuilt
# from scratch, so existing values are simply cleared.
class ChangeAiChatReviewedByToEmployee < ActiveRecord::Migration[8.1]
  def up
    remove_foreign_key :ai_chat_messages, column: :reviewed_by_id
    execute "UPDATE ai_chat_messages SET reviewed_by_id = NULL"
    add_foreign_key :ai_chat_messages, :employees, column: :reviewed_by_id, on_delete: :nullify
  end

  def down
    remove_foreign_key :ai_chat_messages, column: :reviewed_by_id
    execute "UPDATE ai_chat_messages SET reviewed_by_id = NULL"
    add_foreign_key :ai_chat_messages, :users, column: :reviewed_by_id, on_delete: :nullify
  end
end
