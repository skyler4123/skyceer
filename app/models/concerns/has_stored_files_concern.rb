# frozen_string_literal: true

# HasStoredFilesConcern — Atomic purpose: the one DSL that binds a domain record
# to StoredFile slots instead of Active Storage `has_*attached`.
#
# Why it exists: Folder + StoredFile is the single file model (docs/STORAGE.md).
# Every uploaded file lives in a company folder and points back at its owner
# through the polymorphic `attachable` pair plus `attachment_name` (the slot).
# How it works: `has_stored_file :avatar` declares a has_one StoredFile slot,
# `has_stored_files :images` a has_many slot. The association name IS the slot
# name, so the system folder path is `system/<owner_table>/<slot>`. Uploads go
# through Storage::AttachService; `dependent: :destroy` removes the StoredFile
# rows (and purges their blobs) when the owner is destroyed.
# Main associations: adds has_one / has_many StoredFile associations named after
# the slot.
module HasStoredFilesConcern
  extend ActiveSupport::Concern

  class_methods do
    def has_stored_file(name)
      has_one name, -> { where(attachment_name: name.to_s) },
        as: :attachable, class_name: "StoredFile", dependent: :destroy
    end

    def has_stored_files(name)
      has_many name, -> { where(attachment_name: name.to_s) },
        as: :attachable, class_name: "StoredFile", dependent: :destroy
    end
  end
end
