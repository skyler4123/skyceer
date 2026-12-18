# frozen_string_literal: true

# Department::ImageConcern — Atomic purpose: shared multi-image StoredFile slots for
# Department records.
#
# Why it exists: Department images use the same StoredFile slot, validation, and URL
# rules as other imageable models, so the behavior is centralized.
# How it works: has_stored_files :images stores StoredFile rows in the hidden
# system/<table>/images folder (StoredFile owns the :mini / :display variants);
# validates count/size/MIME types against the StoredFile effective fields and
# exposes #image_urls.
# Main associations: adds has_many :images (StoredFile) to includers.
module Department::ImageConcern
  extend ActiveSupport::Concern

  included do
    include HasStoredFilesConcern

    has_stored_files :images

    validate :acceptable_image_attachments

    def acceptable_image_attachments
      return if images.empty?

      if images.size > MAX_IMAGE_ATTACHMENTS
        errors.add(:images, "cannot have more than #{MAX_IMAGE_ATTACHMENTS} images")
      end

      images.each do |image|
        unless image.effective_byte_size.to_i <= MAX_IMAGE_FILE_SIZE
          errors.add(:images, "contains a file that is too big (max #{MAX_IMAGE_FILE_SIZE / 1.megabyte}MB)")
        end

        unless ACCEPTABLE_IMAGE_TYPES.include?(image.effective_content_type)
          errors.add(:images, "must be JPEG, PNG, or GIF")
        end
      end
    end

    def image_urls
      images.map(&:download_url)
    end
  end
end
