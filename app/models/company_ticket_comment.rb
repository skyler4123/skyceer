# frozen_string_literal: true

# CompanyTicketComment — Atomic purpose: one message on a CompanyTicket, authored
# by an Employee — a tenant employee, or a system_employee (platform staff
# identity in the system company) — with at most one image or file.
#
# Why it exists: keeps the support conversation and attachments separate from the
# ticket and records the first staff response for SLA. Authorship is
# Employee-only so ticket history never keys off a login User.
# How it works: belongs to company/company_ticket/employee; after create
# stamps first_responded_at when a system employee replies and writes a
# CompanyTicketLog. Attachments are StoredFile slots (image XOR file) stored
# under system/company_ticket_comments/{image,file} via Storage::AttachService,
# routed by MIME in create_for! (Marcel inference lives here only).
# Main associations: belongs_to :company, :company_ticket, :employee
# (required); has_stored_file :image, :file (StoredFile, XOR).
class CompanyTicketComment < ApplicationRecord
  include HasStoredFilesConcern

  attribute :permission_resource_name, :string, default: -> { self.name }

  # --- Enums ---
  enum :lifecycle_status, LIFECYCLE_STATUS, prefix: true
  enum :workflow_status, WORKFLOW_STATUS, prefix: true

  # --- Associations ---
  belongs_to :company
  belongs_to :company_ticket
  belongs_to :employee

  # Comments take at most ONE image XOR ONE file (not the ticket has_many
  # contract). Images are served via the StoredFile :display variant.
  has_stored_file :image
  has_stored_file :file

  # --- Validations ---
  validates :message, presence: true
  validate :author_in_ticket_company
  validate :ticket_same_company
  validate :acceptable_image_attachment
  validate :acceptable_file_attachment
  validate :only_one_attachment

  after_create :stamp_first_response_and_log

  def self.create_for!(ticket:, employee:, message:, files: [])
    comment = new(company: ticket.company, company_ticket: ticket, employee: employee, message: message)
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

  # Single upload entry point shared by create_for!: routes each file to its
  # slot ("image" or "file") by MIME and persists it through AttachService.
  # Unknown types land in the file slot so the type validation rejects them
  # with a clear message. An occupied slot raises instead of silently
  # replacing — the 422 contract holds, and the caller transaction rolls back.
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
    content_type = routed_content_type(upload)
    content_type.to_s.start_with?("image/") ? "image" : "file"
  end

  def routed_content_type(upload)
    return upload[:content_type] || upload["content_type"] if upload.is_a?(Hash)

    upload.try(:content_type) || infer_content_type(upload)
  end

  def infer_content_type(file)
    return unless file.respond_to?(:path) && file.path.present? && File.exist?(file.path)

    Marcel::MimeType.for(Pathname.new(file.path))
  end

  def acceptable_image_attachment
    return if image.blank?

    unless ACCEPTABLE_TICKET_COMMENT_IMAGE_TYPES.include?(image.effective_content_type)
      errors.add(:image, "must be a PNG or JPEG image")
    end

    unless image.effective_byte_size.to_i <= MAX_TICKET_COMMENT_IMAGE_SIZE
      errors.add(:image, "is too big (max #{MAX_TICKET_COMMENT_IMAGE_SIZE / 1.megabyte}MB)")
    end
  end

  def acceptable_file_attachment
    return if file.blank?

    unless ACCEPTABLE_TICKET_COMMENT_FILE_TYPES.include?(file.effective_content_type)
      errors.add(:file, "must be an Excel file")
    end

    unless file.effective_byte_size.to_i <= MAX_TICKET_COMMENT_FILE_SIZE
      errors.add(:file, "is too big (max #{MAX_TICKET_COMMENT_FILE_SIZE / 1.megabyte}MB)")
    end
  end

  def only_one_attachment
    if image.present? && file.present?
      errors.add(:base, "Attach either an image or a file, not both")
    end
  end

  def stamp_first_response_and_log
    if employee&.system_employee? && company_ticket.first_responded_at.nil?
      company_ticket.update!(first_responded_at: Time.current)
    end
    CompanyTicketLog.record!(ticket: company_ticket, action: :commented, actor: employee)
  end

  def author_in_ticket_company
    return unless employee && company_ticket
    return if employee.system_employee?
    return if employee.company_id == company_ticket.company_id

    errors.add(:employee, "must belong to the ticket's company")
  end

  def ticket_same_company
    return if company_id.nil? || company_ticket.nil?

    if company_id != company_ticket.company_id
      errors.add(:company_ticket, "must belong to the same company")
    end
  end
end
