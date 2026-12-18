# frozen_string_literal: true

# Document::AttachmentConcern — Atomic purpose: shared image and file StoredFile
# slots for Document records.
#
# Why it exists: documents need both image galleries and downloadable files with
# per-kind limits, so the attachment rules live in one place.
# How it works: adds has_stored_files :images and :files (StoredFile rows under
# system/documents/images and system/documents/files via Storage::AttachService),
# validates counts/sizes/MIME types against the StoredFile effective fields, and
# exposes #image_urls/#file_urls. Existing attachments are appended to; blank
# uploads are a no-op.
# Main associations: adds has_many :images and :files (StoredFile) to includers.
module Document::AttachmentConcern
  extend ActiveSupport::Concern

  DOCUMENT_MAX_IMAGES = 10
  DOCUMENT_MAX_IMAGE_SIZE = 1.megabyte
  DOCUMENT_MAX_FILES = 5
  DOCUMENT_MAX_FILE_SIZE = 5.megabytes

  included do
    include HasStoredFilesConcern

    has_stored_files :images
    has_stored_files :files

    validate :acceptable_image_attachments
    validate :acceptable_file_attachments

    def acceptable_image_attachments
      return if images.empty?

      if images.size > DOCUMENT_MAX_IMAGES
        errors.add(:images, "cannot have more than #{DOCUMENT_MAX_IMAGES} images")
      end

      images.each do |image|
        unless image.effective_byte_size.to_i <= DOCUMENT_MAX_IMAGE_SIZE
          errors.add(:images, "contains a file that is too big (max #{DOCUMENT_MAX_IMAGE_SIZE / 1.megabyte}MB)")
        end

        unless ACCEPTABLE_IMAGE_TYPES.include?(image.effective_content_type)
          errors.add(:images, "must be JPEG, PNG, or GIF")
        end
      end
    end

    def acceptable_file_attachments
      return if files.empty?

      if files.size > DOCUMENT_MAX_FILES
        errors.add(:files, "cannot have more than #{DOCUMENT_MAX_FILES} files")
      end

      files.each do |file|
        unless file.effective_byte_size.to_i <= DOCUMENT_MAX_FILE_SIZE
          errors.add(:files, "contains a file that is too big (max #{DOCUMENT_MAX_FILE_SIZE / 1.megabyte}MB)")
        end

        unless ACCEPTABLE_TICKET_FILE_TYPES.include?(file.effective_content_type)
          errors.add(:files, "must be an image, text, PDF, Word, or Excel file")
        end
      end
    end

    def image_urls
      images.map do |image|
        {
          "id" => image.id,
          "filename" => image.name,
          "url" => image.download_url,
          "thumb_url" => image.variant_url(:mini) || image.download_url,
          "byte_size" => image.file_size
        }
      end
    end

    def file_urls
      files.map do |file|
        {
          "id" => file.id,
          "filename" => file.name,
          "url" => file.download_url,
          "byte_size" => file.file_size,
          "content_type" => file.content_type
        }
      end
    end
  end
end
