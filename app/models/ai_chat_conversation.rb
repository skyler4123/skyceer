# frozen_string_literal: true

# AiChatConversation — Atomic purpose: one AI Assistant chat sitting by one
# employee in one company, holding the user questions reported for it.
#
# Why it exists: platform staff review conversations (not isolated questions)
# to see what employees still ask about and where documentation falls short.
# How it works: Rails creates the row at chat-token mint and binds its id
# into the signed token; the Go streamer reports each new user question back
# to Rails, which enqueues a job to store the AiChatMessage. Assistant
# answers are never stored. Triage (status/labels/notes/review) lives here.
# Company/employee names are snapshotted so the row survives staff deletion.
# Main associations: belongs_to :company; belongs_to :employee (optional);
# belongs_to :reviewed_by (system employee, optional); has_many :messages.
class AiChatConversation < ApplicationRecord
  # --- Constants ---
  MAX_LABELS = 12
  MAX_LABEL_LENGTH = 40

  # --- Attributes ---
  attribute :permission_resource_name, :string, default: -> { self.name }

  # --- Enums ---
  enum :triage_status, {
    unreviewed: 0,
    reviewing: 1,
    planned: 2,
    resolved: 3,
    dismissed: 4
  }, prefix: true, default: :unreviewed

  # --- Associations ---
  belongs_to :company
  belongs_to :employee, optional: true
  belongs_to :reviewed_by, class_name: "Employee", optional: true
  has_many :messages, -> { order(created_at: :asc) },
           class_name: "AiChatMessage", foreign_key: :conversation_id, inverse_of: :conversation, dependent: :destroy

  # --- Scopes ---
  scope :with_messages, -> { joins(:messages).distinct }

  # --- Validations ---
  validates :language, inclusion: { in: PUBLISHED_LOCALES.map(&:to_s) }, on: :create

  # --- Callbacks ---
  before_validation :snapshot_names
  before_validation :normalize_labels

  class << self
    # Single source of truth for a label's stored shape. Used by the model
    # callback and the admin label filter.
    def normalize_label(value)
      value.to_s.strip.downcase[0, MAX_LABEL_LENGTH].to_s
    end

    # Top labels across all conversations. PostgreSQL is used for the jsonb
    # aggregation; this is not text search.
    def label_counts(limit: 8)
      sql = <<~SQL.squish
        SELECT label_value, COUNT(*)
        FROM ai_chat_conversations, jsonb_array_elements_text(labels) AS label_value
        GROUP BY label_value
        ORDER BY COUNT(*) DESC, label_value ASC
        LIMIT $1
      SQL

      rows = connection.select_rows(sql, "ai_chat_conversation_label_counts", [ Integer(limit) ])
      rows.map { |label, count| { label: label, count: count.to_i } }
    end
  end

  private

  def snapshot_names
    self.company_name = company.name if company_name.blank? && company
    self.employee_name = employee.name if employee_name.blank? && employee
  end

  def normalize_labels
    self.labels = Array(labels)
      .map { |label| self.class.normalize_label(label) }
      .reject(&:blank?)
      .uniq
      .first(MAX_LABELS)
  end
end
