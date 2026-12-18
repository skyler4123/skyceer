# frozen_string_literal: true

# Shared builders for storage-migration specs (test -> test_backup Disk pair).
module StorageCampaignHelper
  def create_campaign_stored_file(company:, folder:, name: "contract.pdf", bytes: nil)
    record = StoredFile.new(company: company, folder: folder, name: name)
    if bytes
      record.file.attach(io: StringIO.new(bytes), filename: name, content_type: "text/plain")
    else
      record.file.attach(
        io: Rails.root.join("faker/files/Untitled spreadsheet - Sheet1.pdf").open,
        filename: name, content_type: "application/pdf"
      )
    end
    record.save!
    record
  end

  def build_campaign_replica(campaign:, stored_file:, status: :pending)
    blob = stored_file.file.blob
    campaign.replicas.create!(
      stored_file: stored_file, blob_key: blob.key,
      byte_size: blob.byte_size, checksum: blob.checksum, status: status
    )
  end

  def storage_service(name)
    ActiveStorage::Blob.services.fetch(name)
  end

  # Deployment switch (SYNC_TARGET_STORAGE_ENABLE/TARGET_STORAGE) defaults
  # off; sync-path specs opt in per example.
  def enable_storage_sync!
    stub_const("SYNC_TARGET_STORAGE_ENABLE", true)
    stub_const("TARGET_STORAGE", "test_backup")
  end

  # Company factories seed system demo StoredFiles (avatar/images) that are
  # also on the source service; campaign math must count only test files.
  def clear_seeded_system_stored_files!
    StoredFile.joins(:folder).where(folders: { system_managed: true }).find_each(&:destroy!)
  end
end

RSpec.configure { |config| config.include StorageCampaignHelper }
