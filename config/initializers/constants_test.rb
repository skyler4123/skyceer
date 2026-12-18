# frozen_string_literal: true

# Test deployment switch for storage migration dual-write (docs/STORAGE.md
# §10). Off by default; sync-path specs stub the constants per example
# (see spec/support/storage_campaign_helper.rb). TARGET_STORAGE names the
# second Disk service the specs copy to (config/storage.yml).
if Rails.env.test?
  SYNC_TARGET_STORAGE_ENABLE = false
  TARGET_STORAGE = "test_backup"
end
