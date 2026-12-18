# frozen_string_literal: true

# Production deployment switch for storage migration dual-write
# (docs/STORAGE.md §10). Plain config, not secrets: edit + deploy + restart
# web/job processes to change. Enable=false turns the whole copy path off
# even with an active campaign (kill switch); enable=true only allows
# copying toward TARGET_STORAGE, and a campaign may start only when its
# target matches. Cleanup/audit/promote/purge are not gated.
#
# To start a migration: set ENABLE=true here (TARGET_STORAGE already named).
# On promotion day: set ENABLE=false again in the same deploy that switches
# config.active_storage.service to the target.
if Rails.env.production?
  SYNC_TARGET_STORAGE_ENABLE = false
  TARGET_STORAGE = "local"
end
