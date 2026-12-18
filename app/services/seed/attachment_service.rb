# frozen_string_literal: true

class Seed::AttachmentService
  # Seed images are all JPEG today; map known extensions explicitly so the
  # MIME type never becomes "image/jpg" (which owner and StoredFile allowlists
  # reject). Fallback uses Marcel for any future file type in the folder.
  MIME_TYPES = {
    "jpg" => "image/jpeg",
    "jpeg" => "image/jpeg",
    "png" => "image/png",
    "gif" => "image/gif"
  }.freeze

  # Attaches demo images from faker/images/randoms through Storage::AttachService
  # so every seeded image becomes a StoredFile in the owner's hidden system
  # folder. Never generate route URLs here: this runs from boot-time seeding
  # inside config.after_initialize, and Rails draws routes after that hook
  # (production has no lazy route loading).
  def self.attach(record:, relation: :images, number: 2)
    paths = Dir.glob("./faker/images/randoms/*.*").sample(number)
    files = paths.map { |path| file_payload(path) }
    Storage::AttachService.call(owner: record, attachment_name: relation.to_s, files: files)
  end

  def self.file_payload(path)
    extension = File.extname(path).delete_prefix(".").downcase
    content_type = MIME_TYPES[extension] || Marcel::MimeType.for(Pathname.new(path))
    {
      io: StringIO.new(File.binread(path)),
      filename: File.basename(path),
      content_type: content_type
    }
  end
  private_class_method :file_payload
end
