# frozen_string_literal: true

# CompanyTicket::FileAttachmentConcern — Atomic purpose: shared multi-file
# StoredFile slot for CompanyTicket records.
#
# Why it exists: support tickets need bounded file attachments with consistent
# count/size/type validation and URL generation.
# How it works: adds has_stored_files :files (StoredFile rows under
# system/company_tickets/files via Storage::AttachService), validates count,
# size, and allowed MIME types against the StoredFile effective fields, and
# exposes #file_attachment_urls.
# Main associations: adds has_many :files (StoredFile) to includers.
module CompanyTicket::FileAttachmentConcern
  extend ActiveSupport::Concern

  included do
    include HasStoredFilesConcern

    has_stored_files :files

    validate :acceptable_file_attachments

    def acceptable_file_attachments
      return if files.empty?

      if files.size > MAX_TICKET_ATTACHMENTS
        errors.add(:files, "cannot have more than #{MAX_TICKET_ATTACHMENTS} files")
      end

      files.each do |file|
        unless file.effective_byte_size.to_i <= MAX_TICKET_FILE_SIZE
          errors.add(:files, "contains a file that is too big (max #{MAX_TICKET_FILE_SIZE / 1.megabyte}MB)")
        end

        unless ACCEPTABLE_TICKET_FILE_TYPES.include?(file.effective_content_type)
          errors.add(:files, "must be an image, PDF, text, Word or Excel file")
        end
      end
    end

    def file_attachment_urls
      files.map(&:download_url)
    end
  end
end
