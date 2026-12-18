# frozen_string_literal: true

# Development deployment switch for storage migration dual-write
# (docs/STORAGE.md §10). Plain config, not secrets. Enabled toward the
# `local` Disk service so a dev campaign (amazon/RustFS -> local) works out
# of the box; see constants_production.rb for the semantics.
if Rails.env.development?
  SYNC_TARGET_STORAGE_ENABLE = true
  TARGET_STORAGE = "local"
end
