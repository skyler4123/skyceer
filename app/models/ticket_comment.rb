# frozen_string_literal: true

# TicketComment — Atomic purpose: one message on a Ticket, with at most one image
# or one file attachment.
#
# Why it exists: keeps the conversation thread separate from the ticket header and
# preserves author/attachment metadata; creating a comment stamps a TicketLog.
# How it works: belongs to company/ticket/employee; after_create writes a
# commented log. Attachments are StoredFile slots (image XOR file) under
# system/ticket_comments/{image,file} via Storage::AttachService, routed by the
# upload's declared MIME (no Marcel inference here). Unlike
# CompanyTicketComment, TicketComment adds no owner-level type/size limits —
# StoredFile's own allowlist is the only gate.
# Main associations: belongs_to :company, :ticket, :employee (required);
# has_stored_file :image, :file (StoredFile, XOR).
class TicketComment < ApplicationRecord
  include HasStoredFilesConcern

  attribute :permission_resource_name, :string, default: -> { self.name }

  # --- Enums ---
  enum :lifecycle_status, LIFECYCLE_STATUS, prefix: true
  enum :workflow_status, WORKFLOW_STATUS, prefix: true

  # --- Associations ---
  belongs_to :company
  belongs_to :ticket
  belongs_to :employee

  has_stored_file :image
  has_stored_file :file

  # --- Validations ---
  validates :message, presence: true
  validate :employee_in_ticket_company
  validate :ticket_same_company

  after_create :stamp_log

  def self.create_for!(ticket:, employee:, message:, files: [])
    comment = new(company: ticket.company, ticket: ticket, employee: employee, message: message)
    uploaded = Array(files).compact_blank
    attached = []
    Storage::AttachService.with_upload_guard(attached) do
      ActiveRecord::Base.transaction do
        comment.save!
        uploaded.each { |file| comment.attach_routed(file, attached) }
      end
    end
    comment
  end

  def attach_routed(upload, attached = [])
    unless image.nil? && file.nil? && Array(attached).empty?
      raise_multiple_attachments!
    end

    slot = routed_slot(upload)
    attached.concat(Storage::AttachService.call(owner: self, attachment_name: slot, files: [ upload ]))
  end

  def display_attachments
    [ image, file ].compact
  end

  private

  def raise_multiple_attachments!
    errors.add(:base, "Cannot attach both an image and a file")
    raise ActiveRecord::RecordInvalid.new(self), "Cannot attach both an image and a file"
  end

  def routed_slot(upload)
    content_type = if upload.respond_to?(:content_type)
      upload.content_type
    elsif upload.is_a?(Hash)
      upload[:content_type] || upload["content_type"]
    end
    content_type.to_s.start_with?("image/") ? "image" : "file"
  end

  def employee_in_ticket_company
    return unless employee && ticket
    if employee.company_id != ticket.company_id
      errors.add(:employee, "must belong to the ticket's company")
    end
  end

  def ticket_same_company
    return if company_id.nil? || ticket.nil?
    if company_id != ticket.company_id
      errors.add(:ticket, "must belong to the same company")
    end
  end

  def stamp_log
    TicketLog.record!(ticket: ticket, action: :commented, actor: employee)
  rescue StandardError
    nil
  end
end
