# frozen_string_literal: true

# Seed::StorageUsageService — demo storage usage for dev/test (see
# docs/STORAGE.md §7): a "Storage Demo" folder whose files' file_size
# metadata totals 510 MB, plus 13 days of CompanyStorageUsageLog history
# ending yesterday.
#
# The blobs are tiny placeholders; only the metadata sizes are demo-scale
# (the same trick the storage specs use). Downloads therefore return the
# placeholder bytes, not 510 MB — acceptable for a dev seed, and the reason
# this service must never run outside development/test.
#
# Deliberate gaps: no log row for today (run CounterUsageJob to see a live
# charge) and no wallet movement — seeds never deduct credits; historical
# credits_charged values are display demo data only. The day-3 row is a
# skipped scan (company_suspended) so the Storage Logs "not charged" note
# is visible in dev.
class Seed::StorageUsageService
  DEMO_FOLDER_NAME = "Storage Demo"
  SKIPPED_DAYS_AGO = 3

  # Tiny real 2x2 PNG (same pattern as spec/support/storage_file_helper.rb).
  PNG_BYTES = Base64.decode64(
    "iVBORw0KGgoAAAANSUhEUgAAAAIAAAACCAYAAABytg0kAAAAEUlEQVR4nGP4z8DwH4QZYAwAR8oH+WdZGb4YBkAAAABJRU5ErkJggg=="
  ).freeze

  DEMO_FILES = [
    { name: "demo-photo.png", content_type: "image/png", size_mb: 260 },
    { name: "contract.pdf", content_type: "application/pdf", size_mb: 180 },
    { name: "backup.zip", content_type: "application/zip", size_mb: 70 }
  ].map(&:freeze).freeze

  # Oldest → newest daily totals (MB), ending yesterday.
  DEMO_TOTALS_MB = [ 180, 210, 240, 255, 300, 340, 380, 420, 460, 510, 510, 510, 510 ].freeze

  def self.seed_for(company:)
    Seed::EnvironmentGuard.ensure_allowed!
    new(company: company).seed_for
  end

  def initialize(company:)
    @company = company
  end

  def seed_for
    folder = demo_folder
    DEMO_FILES.each { |attrs| demo_file(folder, attrs) }
    seed_history
    true
  end

  private

  def demo_folder
    Folder.find_or_create_by!(company: @company, name: DEMO_FOLDER_NAME)
  end

  def demo_file(folder, attrs)
    file = StoredFile.find_or_initialize_by(company: @company, folder: folder, name: attrs[:name])
    unless file.file.attached?
      file.file.attach(io: demo_io(attrs[:content_type]), filename: attrs[:name], content_type: attrs[:content_type])
    end
    file.save!
    file.update_column(:file_size, attrs[:size_mb].megabytes)
    file
  end

  def demo_io(content_type)
    case content_type
    when "image/png" then StringIO.new(PNG_BYTES.dup)
    when "application/pdf" then StringIO.new("%PDF-1.4\n% demo storage seed\n")
    else StringIO.new("PK\x03\x04 demo storage seed")
    end
  end

  def seed_history
    DEMO_TOTALS_MB.each_with_index do |total_mb, index|
      usage_date = Date.current - (DEMO_TOTALS_MB.size - index)
      skipped = usage_date == Date.current - SKIPPED_DAYS_AGO
      total_bytes = total_mb.megabytes
      due = Storage::CounterService.credits_due(total_bytes)

      CompanyStorageUsageLog.find_or_create_by!(
        company: @company, usage_date: usage_date, scan_index: 0
      ) do |log|
        log.scanned_at = Time.zone.local(usage_date.year, usage_date.month, usage_date.day, 3, 0, 0)
        log.total_bytes = total_bytes
        log.free_tier_bytes = STORAGE_FREE_TIER_BYTES
        log.excess_bytes = Storage::CounterService.excess_bytes(total_bytes)
        log.credits_per_gb_per_day = STORAGE_CREDITS_PER_GB_PER_DAY
        log.scans_per_day = STORAGE_SCANS_PER_DAY
        log.credits_due = due
        log.credits_charged = skipped ? 0 : due
        log.skip_reason = "company_suspended" if skipped
      end
    end
  end
end
