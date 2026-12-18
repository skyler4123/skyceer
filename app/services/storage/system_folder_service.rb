# frozen_string_literal: true

# Storage::SystemFolderService — Atomic purpose: resolve and lazily create the
# hidden per-company folder tree that backs system-created attachments.
#
# Why it exists: StoredFile rows always belong to a Folder; attachments uploaded
# by the app (avatars, entity images, document/ticket files, comment files) are
# not user-arranged browsing folders, so they live under a reserved tree the
# folder browser never shows.
# How it works: `ensure!` walks/finds-or-creates `system` → `<owner table>` →
# `<attachment slot>` in the owner's company, marking every folder
# `system_managed: true`. Creates are wrapped in a savepoint so a concurrent
# first upload (which raises RecordNotUnique against the unique folder indexes)
# does not poison the caller's transaction and re-finds the winner's folder.
# `company_for` resolves the owner's company (nil only for company-less
# owners — AttachService rejects those).
# Docs: docs/STORAGE.md
module Storage
  class SystemFolderService
    def self.company_for(owner)
      owner.respond_to?(:company) ? owner.company : nil
    end

    def self.ensure!(company:, owner:, attachment_name:)
      new(company: company, owner: owner, attachment_name: attachment_name).ensure!
    end

    def initialize(company:, owner:, attachment_name:)
      @company = company
      @owner = owner
      @attachment_name = attachment_name.to_s
    end

    def ensure!
      root = find_or_create!(parent_id: nil, name: STORAGE_SYSTEM_ROOT_NAME)
      resource = find_or_create!(parent_id: root.id, name: @owner.class.table_name)
      find_or_create!(parent_id: resource.id, name: @attachment_name)
    end

    private

    def find_or_create!(parent_id:, name:)
      folder = find_folder(parent_id: parent_id, name: name)
      return folder if folder

      Folder.transaction(requires_new: true) do
        Folder.create!(company: @company, parent_id: parent_id, name: name, system_managed: true)
      end
    rescue ActiveRecord::RecordNotUnique
      find_folder(parent_id: parent_id, name: name) ||
        raise(ActiveRecord::RecordNotFound, "system folder #{name} vanished after unique conflict")
    end

    def find_folder(parent_id:, name:)
      Folder.find_by(company_id: @company.id, parent_id: parent_id, name: name, system_managed: true)
    end
  end
end
