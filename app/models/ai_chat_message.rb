# frozen_string_literal: true

# AiChatMessage — Atomic purpose: one user question sent to the in-product
# AI assistant, stored under its AiChatConversation.
#
# Why it exists: platform staff need to see which parts of the product people
# still ask about so documentation, onboarding, and features can improve.
# The log is internal: companies never see it.
# How it works: one row per user question (answers are never stored). The Go
# streamer reports the newest user question to Rails' internal ingest, which
# enqueues AiChatMessages::RecordJob to create this row idempotently per
# token jti. Company/employee names are snapshotted so the row survives
# staff deletion. content_fingerprint is a normalized hash for future
# "most asked" grouping. Triage lives on the conversation, not here.
# Main associations: belongs_to :company; belongs_to :conversation;
# belongs_to :employee (optional).
class AiChatMessage < ApplicationRecord
  # --- Constants ---
  MAX_CONTENT_LENGTH = 20_000

  # --- Attributes ---
  attribute :permission_resource_name, :string, default: -> { self.name }

  # --- Enums ---
  enum :role, {
    user: 0,
    assistant: 1
  }, prefix: true, default: :user

  # --- Associations ---
  belongs_to :company
  belongs_to :conversation, class_name: "AiChatConversation"
  belongs_to :employee, optional: true

  # --- Validations ---
  validates :content, presence: true, length: { maximum: MAX_CONTENT_LENGTH }
  validates :conversation_id, presence: true
  validates :language, inclusion: { in: PUBLISHED_LOCALES.map(&:to_s) }, on: :create

  # --- Callbacks ---
  before_validation :trim_content
  before_validation :snapshot_names
  before_validation :compute_content_fingerprint

  class << self
    # Case- and punctuation-insensitive hash so the same question asked with
    # different casing or punctuation can be counted together later.
    def fingerprint_for(text)
      normalized = text.to_s.downcase.gsub(/[^\p{Alnum}\s]/, " ").squish
      Digest::SHA256.hexdigest(normalized)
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

  def compute_content_fingerprint
    self.content_fingerprint = self.class.fingerprint_for(content)
  end
end
