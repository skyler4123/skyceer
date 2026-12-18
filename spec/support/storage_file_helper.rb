# frozen_string_literal: true

# Real image bytes for storage specs — a 2×2 PNG decoded from base64.
#
# Why it exists: the thumbnail specs need an upload ImageMagick can actually
# decode, so `StoredFile#thumb_url`/the `:thumb` variant can be exercised
# without committing a binary fixture or using a real-world photo (personal
# data never belongs in specs).
# How to use: `attach_png(record)` attaches the PNG to `record.file` and
# returns the record; `png_bytes` returns the raw bytes.
module StorageFileHelper
  PNG_BASE64 = "iVBORw0KGgoAAAANSUhEUgAAAAIAAAACCAYAAABytg0kAAAAEUlEQVR4nGP4z8DwH4QZYAwAR8oH+WdZbrcAAAAASUVORK5CYII=".freeze

  def png_bytes
    PNG_BASE64.unpack1("m0")
  end

  def attach_png(record, filename: "photo.png")
    record.file.attach(io: StringIO.new(png_bytes), filename: filename, content_type: "image/png")
    record
  end

  # Builds a hash upload accepted by Storage::AttachService.
  def upload_hash(bytes, filename:, content_type:)
    { io: StringIO.new(bytes), filename: filename, content_type: content_type }
  end

  # Persists one or more uploads into an owner's StoredFile slot through the
  # production write path. `files` may be a single hash/upload or an Array.
  def attach_slot(record, slot, files, replace: false)
    uploads = files.is_a?(Hash) ? [ files ] : Array(files)
    Storage::AttachService.call(
      owner: record,
      attachment_name: slot.to_s,
      files: uploads,
      replace: replace
    )
  end
end

RSpec.configure { |config| config.include StorageFileHelper }
