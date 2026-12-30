# frozen_string_literal: true

# AiChatMessage — Atomic purpose: durable log of the questions employees send
# to the in-product AI assistant.
#
# Why it exists: platform staff need to see which parts of the product people
# still ask about so documentation, onboarding, and features can improve. The
# log is internal: companies never see it.
# How it works: one row per user question (answers are not stored in this
# version). The Chat page captures the last user message through
# Companies::ChatsController#record_message. Company/employee names are
# snapshotted so the row survives staff deletion. content_fingerprint is a
# normalized hash for future "most asked" grouping. Labels are free-form,
# normalized, and capped; triage_status tracks the staff review workflow.
# Main associations: belongs_to :company; belongs_to :employee (optional);
# belongs_to :reviewed_by (system employee, optional).
class AiChatMessage < ApplicationRecord
  include AiChatMessage::SearchConcern

  # --- Constants ---
  MAX_LABELS = 12
  MAX_LABEL_LENGTH = 40
  MAX_CONTENT_LENGTH = 20_000

  # --- Attributes ---
  attribute :permission_resource_name, :string, default: -> { self.name }

  # --- Enums ---
  enum :role, {
    user: 0,
    assistant: 1
  }, prefix: true, default: :user
  enum :triage_status, {
    unreviewed: 0,
    reviewing: 1,
    planned: 2,
    resolved: 3,
    dismissed: 4
  }, prefix: true, default: :unreviewed

  # --- Associations ---
  belongs_to :company
  belongs_to :conversation, class_name: "AiChatConversation"
  belongs_to :employee, optional: true
  belongs_to :reviewed_by, class_name: "Employee", optional: true

  # --- Validations ---
  validates :content, presence: true, length: { maximum: MAX_CONTENT_LENGTH }
  validates :conversation_id, presence: true
  validates :language, inclusion: { in: PUBLISHED_LOCALES.map(&:to_s) }, on: :create

  # --- Callbacks ---
  before_validation :trim_content
  before_validation :snapshot_names
  before_validation :normalize_labels
  before_validation :compute_content_fingerprint

  class << self
    # Single source of truth for a label's stored shape. Used by the model
    # callback and the admin label filter.
    def normalize_label(value)
      value.to_s.strip.downcase[0, MAX_LABEL_LENGTH].to_s
    end

    # Case- and punctuation-insensitive hash so the same question asked with
    # different casing or punctuation can be counted together later.
    def fingerprint_for(text)
      normalized = text.to_s.downcase.gsub(/[^\p{Alnum}\s]/, " ").squish
      Digest::SHA256.hexdigest(normalized)
    end

    # Top labels across the whole log. PostgreSQL is used for the jsonb
    # aggregation; this is not text search. LIMIT is a bind parameter so the
    # query never becomes a string-interpolated SQL statement.
    def label_counts(limit: 8)
      sql = <<~SQL.squish
        SELECT label_value, COUNT(*)
        FROM ai_chat_messages, jsonb_array_elements_text(labels) AS label_value
        GROUP BY label_value
        ORDER BY COUNT(*) DESC, label_value ASC
        LIMIT $1
      SQL

      rows = connection.select_rows(sql, "label_counts", [ Integer(limit) ])
      rows.map { |label, count| { label: label, count: count.to_i } }
    end
  end

  private

  def trim_content
    self.content = content.to_s.strip
  end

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

  def compute_content_fingerprint
    self.content_fingerprint = self.class.fingerprint_for(content)
  end
end
