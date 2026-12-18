# frozen_string_literal: true

# Folder + StoredFile become the single file model: every Active Storage
# attachment in the app moves to a StoredFile slot (see docs/STORAGE.md).
#
# - stored_files.attachment_name discriminates the owner slot ("avatar",
#   "images", "files", "image", "file"). Required when attachable is present;
#   nil for plain folder-browser uploads.
# - folders.system_managed marks the hidden per-company `system/<table>/<slot>`
#   tree that backs system-created attachments.
# - The partial root-name index makes the concurrent first-upload race raise
#   RecordNotUnique (Postgres treats NULL parent_id values as distinct in the
#   existing [company_id, parent_id, name] index).
#
# Pre-release: no backfill; databases are dropped and reseeded.
class AddStoredFileSlotsAndSystemFolders < ActiveRecord::Migration[8.1]
  def change
    add_column :stored_files, :attachment_name, :string
    add_index :stored_files, [ :attachable_type, :attachable_id, :attachment_name ],
      name: "index_stored_files_on_attachable_and_attachment_name"

    add_column :folders, :system_managed, :boolean, default: false, null: false
    add_index :folders, [ :company_id, :system_managed ]

    add_index :folders, [ :company_id, :name ], unique: true, where: "parent_id IS NULL",
      name: "idx_folders_root_name_uniq"
  end
end
