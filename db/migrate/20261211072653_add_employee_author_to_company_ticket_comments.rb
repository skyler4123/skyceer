# frozen_string_literal: true

# Ticket comments are authored only by Employees: tenant employees for
# company tickets, and system employees (Employee rows in the system company)
# for Skyceer staff replies. This replaces the polymorphic author
# (author_type/author_id) with a plain employee FK. The app is not released
# yet and dev DBs are rebuilt from scratch, so the backfill below only needs
# to be safe on an empty table; the SQL mappings keep it harmless if rows do
# exist (unmappable legacy rows fall back to the ticket's creator employee).
class AddEmployeeAuthorToCompanyTicketComments < ActiveRecord::Migration[8.1]
  def up
    add_reference :company_ticket_comments, :employee, null: true, foreign_key: true, type: :uuid

    execute <<~SQL
      UPDATE company_ticket_comments
      SET employee_id = author_id
      WHERE author_type = 'Employee'
    SQL

    execute <<~SQL
      UPDATE company_ticket_comments AS ctc
      SET employee_id = (
        SELECT e.id FROM employees AS e
        WHERE e.user_id = ctc.author_id AND e.company_id = ctc.company_id
        ORDER BY e.created_at
        LIMIT 1
      )
      WHERE ctc.author_type = 'User'
        AND EXISTS (
          SELECT 1 FROM employees AS e
          WHERE e.user_id = ctc.author_id AND e.company_id = ctc.company_id
        )
    SQL

    execute <<~SQL
      UPDATE company_ticket_comments AS ctc
      SET employee_id = ct.employee_id
      FROM company_tickets AS ct
      WHERE ct.id = ctc.company_ticket_id AND ctc.employee_id IS NULL
    SQL

    change_column_null :company_ticket_comments, :employee_id, false
    remove_index :company_ticket_comments, name: "index_company_ticket_comments_on_author"
    remove_column :company_ticket_comments, :author_type
    remove_column :company_ticket_comments, :author_id
  end

  def down
    add_column :company_ticket_comments, :author_type, :string
    add_column :company_ticket_comments, :author_id, :uuid
    execute <<~SQL
      UPDATE company_ticket_comments
      SET author_type = 'Employee', author_id = employee_id
    SQL
    change_column_null :company_ticket_comments, :author_type, false
    change_column_null :company_ticket_comments, :author_id, false
    add_index :company_ticket_comments, [ :author_type, :author_id ], name: "index_company_ticket_comments_on_author"
    remove_reference :company_ticket_comments, :employee, foreign_key: true, type: :uuid
  end
end
