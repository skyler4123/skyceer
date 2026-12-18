# Storage (Folder + StoredFile)

> **Status**: Live v1. Company-scoped S3-like storage with metering-ready audit.
> Roots act as buckets; files live only inside folders. Direct Rails
> upload/download; no BYOS or credit deduction yet. All app attachments
> (avatars, entity images, document/ticket/comment files) now go through the
> same Folder + StoredFile model — see §2.

## 1. Models

| Model | File | Key columns |
|-------|------|-------------|
| `Folder` | `app/models/folder.rb` | `company_id`, `parent_id` self-join, `name` unique per `[company_id, parent_id]`, `system_managed` (hidden system tree flag) |
| `StoredFile` | `app/models/stored_file.rb` | `company_id`, `folder_id` required, `attachable_type/id` polymorphic (optional), `attachment_name` owner slot (required when attachable is present), `file_size`, `extension`, `content_type`, `has_one_attached :file` (+ browser and slot variants) |

- `Folder` is a self-referential tree. Unique `[company_id, parent_id, name]`
  plus a partial root index on `[company_id, name] WHERE parent_id IS NULL`
  (Postgres treats NULL `parent_id` values as distinct) so concurrent
  first-upload races raise `RecordNotUnique`. Validations require same-company
  parent, no self-parent, no cycle, and the system-folder rules in §2.
- `StoredFile#attachment_name` is the owner slot (`"avatar"`, `"images"`,
  `"files"`, `"image"`, `"file"`, `"source_file"`). It is required when
  `attachable` is present and `nil` for plain folder-browser uploads.
- `StoredFile#sync_file_metadata` (`before_save`) copies blob audit columns so
  billing can `SUM(file_size)` without touching blobs. Owner-level validations
  run against `effective_content_type` / `effective_byte_size` (read from the
  attached blob when present, otherwise the columns) because validation runs
  before that `before_save`.
- `StoredFile` validations: `name` presence/max 255; `attachment_name` required
  when `attachable_id` is present and paired with an attachable; folder and
  attachable must belong to the same company; file must be attached;
  `ACCEPTABLE_STORED_FILE_TYPES` + `STORED_FILE_MAX_SIZES_BY_TYPE` via
  `acceptable_file` / `file_category`.
- `HasStoredFilesConcern` (`app/models/concerns/has_stored_files_concern.rb`)
  is the one DSL for attachment slots:
  - `has_stored_file :avatar` → `has_one :avatar, -> { where(attachment_name: "avatar") }, as: :attachable, class_name: "StoredFile", dependent: :destroy`
  - `has_stored_files :images` → the matching `has_many`.
  - The association name **is** the slot name, so the system folder path is
    `system/<owner.class.table_name>/<attachment_name>`.
  - `dependent: :destroy` removes the StoredFile rows when the owner is
    destroyed; each StoredFile's blob is purged through
    `has_one_attached :file, dependent: :purge_later`.
- `Company` declares `has_many :folders` / `has_many :stored_files` **without**
  `dependent: :destroy`. Teardown runs in `before_destroy
  :destroy_storage_cascade` after every earlier dependent association: it
  destroys StoredFiles individually, then folders deepest-first so every
  parent is empty before `Folder#prevent_destroy_if_not_empty` sees it.
  `Company#destroy` wraps teardown in `Company.with_destroy_cascade(id)`
  (thread-local) so the owner Employee and owner role/policy appointment
  immutability guards allow deletion only during their own company's destroy.
  `property_mappings` is declared last among dependent associations because
  resource records restrict deletion while they still reference their mapping.
- `Storage::StatisticsService` includes system-stored files in totals; the
  `total_folders` count is `company.folders.visible.count`, so hidden system
  folders are excluded from that card.

## 2. System folder tree and Storage::AttachService

Every app-created attachment has an owner record and slot:
`Employee#avatar`; `Branch/Brand/Customer/Department/Employee/Product/Service#images`;
`Document#images/#files`; `CompanyTicket#files`;
`CompanyTicketComment#image/#file`; `TicketComment#image/#file`; and
`Import#source_file` (in the import's visible folder, with
`attachment_name: "source_file"`).

### Hidden system tree

- `Storage::SystemFolderService.ensure!(company:, owner:, attachment_name:)`
  finds or creates `system` → `<owner.class.table_name>` → `<attachment_name>`
  in the owner's company, marking each folder `system_managed: true`. Each
  create uses a savepoint and rescues `ActiveRecord::RecordNotUnique` by
  re-finding the winner's folder (safe inside a caller transaction).
- Root name `STORAGE_SYSTEM_ROOT_NAME = "system"` is reserved
  case-insensitively for non-system root folders (`Folder#name_not_reserved`).
  Normal folders cannot be created under a `system_managed` folder
  (`parent_not_system_managed`), and persisted system folders cannot be
  renamed, reparented, or unflagged (`system_managed_immutable`).
- `Folder.visible` (`where(system_managed: false)`) is the scope every browser
  query uses (`Companies::FoldersController`, `Companies::StoredFilesController`,
  `Storage::StatisticsService#total_folders`). Hidden folders/files are never
  listed; direct access to a hidden/foreign folder or file id returns 404 JSON
  with an `errors` array (including `GET folders?parent_id=<hidden id>`).

### `Storage::AttachService`

`Storage::AttachService.call(owner:, attachment_name:, files:, replace: false)`
is the single write path for owner-slot attachments:

1. Resolve the owner's company via `SystemFolderService.company_for(owner)`
   (`owner.company`). A company-less owner (e.g. a `Customer`) raises
   `ActiveRecord::RecordInvalid` with `company: "is required to attach files"`
   and persists nothing.
2. Compact-blank `files`; an empty/blank list returns `[]` (no-op).
3. Reject an occupied `has_one` slot unless `replace: true` (errors on the
   existing slot; callers wanting to swap pass `replace: true`).
4. Ensure the system folder leaf, then build unsaved candidate StoredFiles
   directly (`StoredFile.new`) — **not** through the has_one association writer,
   because Rails' `build_<has_one>` immediately replaces/destroys the previous
   target. Candidate `name` comes from the upload filename before validation
   (StoredFile validates `name` before `before_save :sync_file_metadata`).
5. Validate **every** candidate first, then validate the owner with the
   candidates temporarily visible through the association target (restoring or
   resetting the association afterwards). Any invalid candidate or owner raises
   `ActiveRecord::RecordInvalid` and persists nothing (all-or-nothing batch
   validation).
6. Save all candidates in a transaction. Uploads run in Active Storage's
   `after_commit`; for `replace: true`, capture the previous persisted has_one
   record and destroy it only after the new save succeeds, so a failed
   replacement leaves the old avatar intact.
7. Storage-failure handling at the caller transaction boundary:
   `AttachService.with_upload_guard(records)` wraps the caller's transaction.
   If the storage upload raises at commit, persisted records whose object is
   missing are discarded via `StoredFile#discard_failed_upload!` and the first
   failure is raised as `ActiveRecord::RecordInvalid` with
   `UPLOAD_FAILED_MESSAGE` (`"upload failed. Please try again."`). Validation
   failures raise before any save. Nested callers (e.g. Documents/ticket
   comments) must wrap their transaction in `with_upload_guard(attached)`; a
   failed upload after DB commit can leave scalar edits saved while the
   attachment records are discarded.

**Direct-attach exceptions (locked):** only two places call
`stored_file.file.attach` directly instead of `AttachService`:

1. `Companies::StoredFilesController#create` — folder-browser upload. It saves
   a StoredFile with no attachable/attachment_name; on any storage failure it
   calls `discard_failed_upload!` and returns a 422 `errors` toast so the folder
   never lists a phantom file.
2. `Imports::FileIngestService` — import CSV source ingest in the import's
   visible folder, setting `attachment_name: "source_file"` and `metadata`
   row count.

Avatars, entity images, document attachments, support ticket files, and
comment images/files must all use `Storage::AttachService`.

## 3. Constants and variants

In `config/initializers/constants.rb`:

- `ACCEPTABLE_STORED_FILE_TYPES` — image, txt/csv, pdf, doc/docx, xls/xlsx, zip/rar MIME allowlist.
- `STORED_FILE_MAX_SIZES_BY_TYPE` — `{ image: 10MB, pdf: 20MB, office: 20MB, text: 5MB, archive: 50MB }`.
- `STORAGE_SYSTEM_ROOT_NAME` — `"system"` (reserved root name, case-insensitive).
- `STORAGE_THUMB_DIMENSIONS` (320×320), `STORAGE_PREVIEW_DIMENSIONS`
  (1600×1600) — folder-browser card/list thumb and detail preview.
- `STORAGE_MINI_DIMENSIONS` (50×50) / `STORAGE_DISPLAY_DIMENSIONS` (800×800)
  — shared entity thumb and ticket/comment display variants.
- `AVATAR_*_DIMENSIONS` / `AVATAR_MAX_FILE_SIZE` / `AVATAR_ACCEPTABLE_TYPES`
  — avatar variants and limits (see `docs/AVATAR.md`).

Validation maps MIME → category (`image/`, `application/pdf`, text, archive,
else office) and rejects over-limit with `errors` array.

`StoredFile` declares `:thumb`, `:preview`, `:mini`, `:medium`, `:profile`,
`:display`, `:card`, and `:full` variants on its `file` attachment. Variants
are processed lazily; `StoredFile#variant_url(name)` returns a representation
redirect path (or `nil` for non-images / failures) **without** calling
`.processed`. `display_url`, `thumb_url`, `preview_url`, and
`download_url(disposition: "attachment")` wrap the routes. Variants live beside
the original in the same bucket and are purged with the blob, so deletion stays
a hard delete.

## 4. Backend

Routes (`config/routes.rb` under `companies`):

- `resources :folders`
- `resources :stored_files { member get :download }`
- `resource :storage_statistics, only: :index`

Controllers (Shell-First, `errors` plural):

- `Companies::FoldersController` — index **visible** roots (plus
  `?parent_id=` children listing kept for API/deep-link use; hidden/unknown
  parent id returns 404 JSON `errors`), show visible subfolders + a page of
  files + `pagination` (`STORAGE_FILES_PER_PAGE`, `?page=N`; an out-of-range
  HTML page redirects to the last real page), create/update/destroy JSON.
- `Companies::StoredFilesController` — index `?folder_id=` over visible files,
  create multipart `{ stored_file: { folder_id, name?, file,
  attachable_type/id? } }` (direct-attach exception above), download redirects
  to `rails_blob_path`, destroy purges via `dependent: :purge_later`. Show,
  download, and destroy resolve through visible files only (hidden/foreign →
  404 JSON).
- Policies `Companies::FoldersPolicy`, `Companies::StoredFilesPolicy`
  (`record.can?`); owner bypasses via `all/all`.
- Object storage is the `amazon` S3 service in `config/storage.yml`
  (RustFS locally, Cloudflare R2 in production). It sets
  `request_checksum_calculation: when_required`: the AWS SDK's default
  (`when_supported`) adds a CRC32 checksum on top of ActiveStorage's
  `Content-MD5`, and R2 rejects that combination with
  `Aws::S3::Errors::InvalidRequest` ("You can only specify one non-default
  checksum at a time") while RustFS accepted it. The upload then fails
  *after* the DB rows commit, leaving a listed file whose object does not
  exist (download 404s). Do not remove that key. Any storage failure during
  upload goes through `StoredFile#discard_failed_upload!` and returns a 422
  `errors` toast, so the folder never lists a file that has no object; retry the
  upload to store the file for real.

### Owner slots and update semantics

| Owner | Slot | Notes |
|---|---|---|
| `Employee` | `avatar` (`has_one`) | Replaced via `AttachService` `replace: true` (old destroyed only after new commits). |
| `Branch`, `Brand`, `Customer`, `Department`, `Employee`, `Product`, `Service` | `images` (`has_many`) | Max 3, 1MB each, JPEG/PNG/GIF; URLs via `download_url`. |
| `Document` | `images`, `files` (`has_many`) | Max 10 images (1MB each) + max 5 files (5MB each); update **appends** new uploads and keeps existing ones, blank file params are a no-op; no editor removal path. |
| `CompanyTicket` | `files` (`has_many`) | Max 5, 5MB each, images/PDF/text/Word/Excel. |
| `CompanyTicketComment` | `image` / `file` (`has_one`, XOR) | Image PNG/JPEG max 2MB; file Excel max 1MB; routed by MIME in `create_for!`. |
| `TicketComment` | `image` / `file` (`has_one`, XOR) | Routed by declared MIME; no owner-level type/size limits (StoredFile allowlist only). |
| `Import` | `source_file` (`has_one` in the import's visible folder) | Direct attach via `Imports::FileIngestService`; `attachment_name: "source_file"`. |

Document and comment controllers wrap saves + attachment calls in a transaction
and `Storage::AttachService.with_upload_guard(attached)`; invalid uploads roll
back the owner save, while storage failures discard the failed StoredFile(s)
and return 422.

## 5. Frontend

- Sidebar group `storage` + item `folders` (`sidebar_items.js`), labels in
  `dictionary.js`, paths in `url_helpers.js`, JSDoc in `types.js`.
- `Companies_Folders_IndexController` — roots grid of folder tiles (shared
  `storageFolderTileHTML`) + New Folder modal; "No folders yet" empty state.
- `Companies_Folders_ShowController` — folder detail: toolbar with
  **Cards | List** toggle (persisted in `localStorage["storage_view_mode"]`,
  default Cards), **Upload Files**, **New Folder**, **Delete**; breadcrumb;
  Cards grid (image `<img>` thumbnails, typed icons for everything else) or
  List table (Name / Type / Size / Modified with 40px thumbs); drag-and-drop
  anywhere on the panel uploads through the same per-file POST loop; 24 files
  per page via `Helpers.pagination` (files only — subfolders are never
  paginated); "This folder is empty" empty state with a first-upload CTA; the
  single guarded Delete button (`confirm()`; success redirects to parent/roots,
  blocked delete toasts and stays).
- `storage_helpers.js` — the one owner of the view-mode preference and the
  extension/category → icon mapping (`storageFileIcon`) plus the shared folder
  tile markup (`storageFolderTileHTML`).
- `Companies_StoredFiles_ShowController` — image preview (a `:preview`
  representation, with an icon fallback when the image cannot load), file
  metadata, Download link, and the single guarded Delete button (`confirm()`,
  redirects to parent folder).
- `Companies_Folders_NewModalController` — `form()` + `handleSubmit` →
  `reloadThenToast()` on success, `error.errors` toast on failure; parent
  preset via `window.pendingFolderParentId` (set by index/show before open).
- Entity/document/ticket/comment upload inputs post the new slot params
  (`user[avatar]`, `document[images][]`, `document[files][]`,
  `company_ticket[files][]`, `company_ticket_comment[files][]`).

## 6. Seeding and reset

- `Seed::AttachmentService.attach(record:, relation: :images, number: 2)` reads
  demo files from `faker/images/randoms` and calls `Storage::AttachService`
  with hash payloads; `MIME_TYPES` maps `.jpg`/`.jpeg` → `image/jpeg` (not
  `image/jpg`) so validation passes.
- Entity seeders (branch, brand, customer, department, product, service) attach
  `relation: :images`; `Seed::EmployeeService` attaches `relation: :avatar,
  number: 1` plus `relation: :images, number: 2`. A seeded company therefore
  starts with system StoredFiles (owner avatar + two images) that count toward
  Storage Statistics; specs asserting deterministic totals clear them in setup.
- `Seed::ResetService` removes ActiveStorage tables from `SYSTEM_TABLES` (they
  are wiped with every other model table) and purges every
  `ActiveStorage::Attachment` first, then every `ActiveStorage::Blob`, before
  the `delete_all` pass — so reseeding leaves no orphan storage objects.

## 7. Testing

- Models: `spec/models/folder_spec.rb`, `spec/models/stored_file_spec.rb`,
  `spec/models/company_spec.rb` (destruction cascade with system tree +
  nested visible folders), `document_spec.rb`, ticket/comment specs,
  `user_spec.rb` — real `faker/files/*` uploads assert blob + `file_size`
  sync; image variants/URLs; owner slot validations; cross-company, disallowed
  type, oversize failures; company destroy cleans StoredFiles, folders, and
  referenced rows.
- Services: `spec/services/storage/system_folder_service_spec.rb` (tree
  `system/<table>/<slot>`, per-company isolation, idempotency incl.
  concurrent-create rescue, company-less owner), `attach_service_spec.rb`
  (batch validation all-or-nothing, failed replace keeps old, storage failure
  discard, upload guard), seed attachment/reset specs.
- Requests: `folders_controller_spec.rb`, `stored_files_controller_spec.rb`
  (hidden system folders/files excluded + 404 JSON, pagination/upload/download
  behavior), `documents_controller_spec.rb` (append semantics, upload failure
  guard), ticket/ticket-comment controllers, `users_avatar_spec.rb`,
  `storage_statistics_controller_spec.rb`.
- Features: `spec/features/companies/folders/{index,show}_spec.rb`,
  `documents/{show,new,edit}_spec.rb`, `company_tickets/show_spec.rb`,
  `storage_statistics/index_spec.rb`, my profile/mobile profile/tickets specs.
- Helpers: `spec/support/storage_file_helper.rb` (`upload_hash`,
  `attach_slot`).

## 8. Storage Statistics page

Read-only company-wide overview of storage usage at
`GET /companies/:company_id/storage_statistics` — sidebar item
`storage_statistics` in the `storage` group, next to Folders.

### Backend

- `Companies::StorageStatisticsController#index` — Shell-First (HTML shell +
  JSON), payload cached in `Rails.sync_cache` under
  `CacheKeyService.company_storage_statistics(company_id)` with
  `CACHE_DEFAULT_EXPIRY` (1 hour). **No invalidation hooks** — after
  uploads/deletes the page keeps serving the cached numbers until the TTL
  passes; delete the key
  (`Rails.sync_cache.delete(CacheKeyService.company_storage_statistics(company_id))`)
  to refresh (the specs do exactly this).
- `Storage::StatisticsService.call(company:)` — aggregates the `StoredFile`
  audit columns only (`file_size`, `content_type`), never blobs. It sums **all**
  company StoredFiles, including hidden system-stored avatar/entity/document/
  ticket attachments; `total_folders` counts `company.folders.visible` only.
  Buckets are the 5 upload categories
  (`STORED_FILE_MAX_SIZES_BY_TYPE.keys`: image, pdf, office, text, archive),
  zero-filled in that order; the MIME→bucket mapping lives in
  `StoredFile.file_category` (also drives `#max_size_for`).
- JSON contract:
  `{ total_size, total_files, total_folders, by_type: [{ type, count, size }] }`
  (bytes; `type` is the bucket string).
- Policy `Companies::StorageStatisticsPolicy#index?` →
  `record.can?(:read, StoredFile)` — anyone who can read stored files can open
  the page; owner bypass applies.

### Frontend

- `Companies_StorageStatistics_IndexController` — stat cards (Total Used /
  Total Files / Total Folders), two ApexCharts donuts (Storage by Type,
  Files by Type), a breakdown table, and a "No files yet" empty state when the
  company has no files. Test hooks: `[data-statistic=…]` cards,
  `[data-statistic-type=…]` rows, `[data-chart-container="size"|"count"]`
  with `data-chart-series` (JSON bytes) written after render.
- `Helpers.company_storage_statistics_path(cid)` + sidebar registry entry in
  `sidebar_items.js` (`pie_chart` icon); labels in `dictionary.js`.

### Testing

- `spec/models/stored_file_spec.rb` (`.file_category` mapping),
  `spec/requests/companies/storage_statistics_controller_spec.rb` (totals,
  zeroed buckets, system-stored file inclusion + hidden-folder exclusion,
  shell, 403 + `errors`, cached-then-cleared),
  `spec/features/companies/storage_statistics/index_spec.rb` (sidebar link,
  cards + charts, BE seeding + cache clear moves the charts, empty state).

## 9. Non-goals (v1)

BYOS `CompanyStorage`, signed/indirect URLs, versioning, quotas, credit
deduction — audit columns exist so charging can sum later. Provider
migration is §10; it does not add BYOS or per-company providers.

## 10. Storage migration campaigns (provider promotion)

> **Status**: Live. One campaign at a time copies every `StoredFile` original
> from a source Active Storage service to a target service, then promotes the
> target. Between campaigns the system is single-provider exactly as before;
> the backup/target exists only while a campaign runs, and the cycle repeats
> (amazon → local → R2 → …) with a new campaign each time.

### Models (the ledger)

| Model | Table | Key columns |
|---|---|---|
| `StorageCampaign` | `storage_campaigns` | `source_service`, `target_service`, `status` (`STORAGE_CAMPAIGN_STATUS`: pending → backfilling → verifying → promoting → soaking → completed, plus cancelled/rolled_back), `paused_at`, `last_swept_stored_file_id` (sweeper cursor), `snapshot_total_files/bytes`, `audit_checked_count/mismatch_count`, `audited_at`, `started_at`, `promoted_at`, `completed_at` |
| `StorageReplica` | `storage_replicas` | `campaign_id`, `stored_file_id` (unique per campaign, FK cascade), `blob_key`/`byte_size`/`checksum` snapshots, `status` (`STORAGE_REPLICA_STATUS`: pending → copying → verified/failed, obsolete, cleaned), `attempts`, `last_error` (sanitized), `verified_at`, `promoted_at`, `cleaned_at` |

Provider identity is **not** duplicated per file: new uploads follow
`config.active_storage.service`, existing files follow
`active_storage_blobs.service_name`, and a replica's copy is always
`target_service` + the same blob key. `StoredFile.metadata` is untouched.
Service definitions in `config/storage.yml` must stay while any blob
references them (flip audit: `ActiveStorage::Blob.group(:service_name).count`).

### Lifecycle (admin UI, or equivalent console commands)

Every step below is a button on Admin → Storage Sync (status-gated, destructive
steps two-step confirmed, every action stamps an `admin_actions` audit entry
on the campaign); the console form named in each step is the same method/job
the button calls.

Adding a target means adding a named entry to `config/storage.yml` (the name
is permanent — blobs store it later; credentials via `constants.rb`). The
deployment switch is plain per-environment config (not secrets, no ENV): `SYNC_TARGET_STORAGE_ENABLE` /
`TARGET_STORAGE` in `config/initializers/constants_production.rb` /
`constants_development.rb` / `constants_test.rb` — edit + deploy + restart
web+job to change (production ships `false`/`"local"`, development
`true`/`"local"`). Copying runs only when the switch is on **and** names the
campaign's target; off/mismatched pauses the whole copy path
(cleanup/audit/promote/purge are not gated).
Steps below run in `bin/rails console` (or `bin/rails runner "…"`):

1. Deploy with the switch on (above), then
   `campaign = StorageCampaign.create!(source_service: "amazon", target_service: "local")`
   — validates both services exist in `storage.yml`, differ, and no other
   campaign is active (model validation + partial unique index).
2. `campaign.start!` — source must equal the running default service and the
   deployment switch must match the target (else it refuses and names the
   env to set); snapshots totals; dual-write on: `StoredFile`
   `after_commit(on: :create)` registers a replica via
   `Storage::ReplicaRegistrarService` and enqueues the copy.
3. Backfill — `StorageCampaigns::SweeperJob` (recurring, 5 min) calls
   `Storage::CampaignSweeperService`: registers replicas for pre-existing
   source blobs after the cursor, resets stale `copying` rows, then enqueues
   due jobs within `STORAGE_SYNC_BATCH_COUNT`/`STORAGE_SYNC_BATCH_BYTES`
   (the speed control — defaults 2,000 files / 100 MB per tick ≈ 29 GB/day
   long-term pace, so today's ~10 GB finishes in ~8–9 hours; raise via ENV
   for TB-scale deadlines; `pause`/`resume` stop/start instantly). All
`storage_sync`-queue jobs also declare `queue_with_priority` tiers from
`JOB_PRIORITIES` (cleanup `high` 10, lifecycle ops `normal` 50, bulk copies
`low` 100; Solid Queue claims priority-ascending, app jobs default to 0),
so sync only runs when no normal job is waiting on the shared pool — it must
never starve imports/checkouts/mailers. Copy jobs
   (`StorageReplicas::SyncJob`, queue `storage_sync`) atomically claim,
   stream `blob.open → target.upload(checksum:)`, verify, and mark
   verified/failed (polynomial retry, `STORAGE_SYNC_MAX_ATTEMPTS`).
4. `campaign.begin_verification!` (zero pending/copying/failed) →
   `StorageCampaigns::AuditJob.perform_now(campaign.id)` (existence probe
   for every verified copy + full-checksum download for a random sample of
   `STORAGE_SYNC_AUDIT_SAMPLE_COUNT`; mismatches go back to failed).
5. `campaign.begin_promotion!` (clean audit) →
   `StorageCampaigns::PromoteJob.perform_now(campaign.id)` (batched
   `service_name` flip for verified replicas only, resumable via
   `promoted_at`; the job re-enqueues itself per batch). Variants are not
   copied; with `track_variants` off they follow the parent blob and
   regenerate on the target.
6. **Deploy** with `config.active_storage.service = :<target>` **and**
   `SYNC_TARGET_STORAGE_ENABLE=false` in the per-env constants file
   (restart web+job), then
   `campaign.mark_promoted!` — refuses unless the running config shows the
   target and no unpromoted/unfinished replicas remain.
7. Soak — old copies retained for rollback:
   `StorageCampaigns::RollbackJob.perform_now(campaign.id)` flips promoted
   blobs back and deletes target copies (files created during the soak stay
   on the target and keep reading from it), then redeploy the source as
   default.
8. `StorageCampaigns::PurgeJob.perform_now(campaign.id)` — batched delete of
   source copies, then the campaign completes itself. Replica rows are
   pruned `STORAGE_CAMPAIGN_REPLICA_RETENTION_DAYS` after completion
   (`StorageReplicas::PruneJob`, daily); the campaign summary stays.
   `campaign.cancel!` (pre-promotion) cleans up target copies instead.
   Pause/resume: `campaign.pause!` / `campaign.resume!`; retry failures:
   `campaign.reset_failed_replicas!`; counts: `campaign.replica_counts`.

Deletion during a campaign/soak: `StoredFile#before_destroy` enqueues
`StorageReplicas::CleanupJob` (captured key+provider args) for the target
copy — and the source copy when already promoted — alongside the normal
`purge_later` of the serving copy. After purge/completion, deletion is the
plain single-provider path again.

### Adding a new storage provider

A provider is a named entry in `config/storage.yml`; the name is permanent
(blobs store it in `service_name` at promotion) — never rename an entry, and
never remove one while `ActiveStorage::Blob.group(:service_name)` still
counts blobs on it. Two shapes cover every case:

```yaml
# S3-compatible (AWS S3, R2, MinIO/RustFS, Wasabi, …) — same shape as `amazon`:
r2:
  service: S3
  access_key_id: <%= R2_ACCESS_KEY_ID %>
  secret_access_key: <%= R2_SECRET_ACCESS_KEY %>
  region: us-east-1
  bucket: skyceer-prod-files
  endpoint: <%= R2_ENDPOINT_URL %>
  force_path_style: true
  request_checksum_calculation: when_required   # required for R2, see §4
# Disk on the app server's own volume:
archive:
  service: Disk
  root: <%= Rails.root.join("storage_archive") %>
```

Declare new credentials as constants via `resolve_env` in
`config/initializers/constants.rb` (see `docs/ENVIRONMENT.md`) — never read
ENV in `storage.yml` outside the existing `AWS_*` constants. Restart
web+job after adding an entry (service configs load at boot); it then
appears automatically in the Storage Sync create panel's target list.

> **Expert shortcut (S3 → S3 only):** repointing the existing `amazon`
> entry's endpoint/bucket at a second bucket whose object keys were synced
> externally (same blob keys **and** `variants/` prefix) switches every
> `amazon` blob at once — no campaign or flip needed, but also no dual-write
> safety window. The campaign path above is the default for a reason.

### Worked runbook: amazon → local (production)

1. **Pre-deploy:** confirm the PDP gate for the target (§10 below), confirm
   `local` exists in `storage.yml` and its root volume is mounted on every
   web/job host, and note the current default (`Admin → Storage Sync`
   provider card, or `StorageCampaign.configured_default_service`).
2. **Deploy the switch on:** in `config/initializers/constants_production.rb`
   set `SYNC_TARGET_STORAGE_ENABLE = true` (`TARGET_STORAGE` is already
   `"local"`); deploy/restart web+job.
3. **Create + start** in Admin → Storage Sync (target `local`). Watch the
   card: progress should advance every tick; the counts row is the source
   of truth, the file count is the snapshot from step 2 of the lifecycle.
4. **Verify:** Begin verification → Run audit → wait for `AUDITED` stamp
   with 0 mismatches. Mismatches: Retry failed copies → Run audit again.
5. **Promote flip:** Begin promotion → Run promotion. Existing files now
   resolve to `local`; new uploads still write to `amazon` until step 6.
6. **Deploy the switch:** `config/environments/production.rb` — set the
   winning (second) block to `config.active_storage.service = :local` —
   **and** `SYNC_TARGET_STORAGE_ENABLE = false` in
   `constants_production.rb`; restart web+job. Then **Mark promoted**
   (it refuses until the running config shows `local`).
7. **Soak checks:** spot-open images/documents (variants regenerate lazily
   on first view — slow first view is expected, 404s are not), then check
   `ActiveStorage::Blob.group(:service_name).count` — source should count
   only files created in the flip→deploy gap (normally ~0 after draining).
8. **Purge:** Purge old copies from the UI. When the campaign shows
   `completed`, the source bucket/volume may be decommissioned; the
   `amazon` entry in `storage.yml` stays until the group count above is
   zero for it. Rollback (step 7 of the lifecycle) is only available
   before this purge finishes.

### Speed tuning

Pace is the per-tick enqueue budget (`STORAGE_SYNC_BATCH_BYTES` /
`STORAGE_SYNC_BATCH_COUNT`, sweeper every 5 minutes = 288 ticks/day):

| Bytes/tick | ≈ per day | 10 GB | 10 TB |
|---|---|---|---|
| 100 MB (current default) | 29 GB/day | ~8–9 h | ~1 year |
| 384 MB | 110 GB/day | ~2–3 h | ~95 days |
| 1 GB | 290 GB/day | ~35 min | ~35 days |

Formula: `MB/tick ≈ target GB/day × 1000 ÷ 288`. Keep the count cap above
`bytes-per-tick ÷ average file size` or it binds first. Actual throughput
also needs the shared job pool to keep up (`config/queue.yml` threads ×
`JOB_CONCURRENCY`; watch the `storage_sync` queue in Mission Control) —
raising the budget beyond worker capacity grows backlog, not speed.
Remember the budget is an *average* pace: each tick's batch copies as fast
as workers can go, then idles until the next tick. Dual-write copies of new
uploads bypass the budget (they're immediate by design).

### Troubleshooting

| Symptom | Check | Fix |
|---|---|---|
| Start refused ("deployment switch is off…") | Admin provider card switch line; `constants_<env>.rb` values; did web+job restart after editing? | Set enable/target in the per-env constants file, restart, Start again |
| Progress not moving | Paused badge? Switch-mismatch banner? Sweeper recurring job running (Mission Control)? `storage_sync` backlog? | Resume; fix switch; a long backlog drains at worker speed — raise `JOB_CONCURRENCY` or budget |
| Failed copies growing | Failed table `last_error` | Transient errors retry via sweeper (15-min backoff); "source object missing" needs the object restored upstream first — retry cannot fix it |
| Replica stuck in `copying` | `last_attempt_at` age | Sweeper resets stale claims after `STORAGE_SYNC_STALE_COPYING_MINUTES` (30) |
| Audit mismatches | Failed table shows `audit: target copy missing` | Retry failed copies (verifying) → wait for verified → Run audit again → mismatch count must reach 0 |
| Begin verification/promotion refused | The toast names the blocking counts | Finish/retry the named replicas; promotion also needs a clean audit stamp |
| Mark promoted refused | Provider card still shows old default? Unpromoted count > 0? | Complete the step-6 deploy/restart first; re-run Run promotion |
| 404s right after promotion | Which objects? variants regenerate lazily (expected slow, not 404); originals 404 = flip/out-of-sync problem | Roll back during soak |
| Rollback button gone | Campaign `completed` (purge finished) | Irreversible by design — source copies are deleted |

### Local rehearsal drill

Development ships with the switch on (`constants_development.rb`:
`true`/`"local"`, primary still `amazon`/RustFS). Rehearse the full runbook
on seeded/demo data only: create `amazon → local` in the UI, watch copies
appear under `storage/<key[0..1]>/<key[2..3]>/<key>`, walk it to `soaking`
(**without** flipping `development.rb`'s default — `mark_promoted` will
correctly refuse), then Roll back and confirm target copies are cleaned.
The automated equivalent is `spec/services/storage/promotion_service_spec.rb`
(real Disk→Disk drill on `test`/`test_backup`).

### Admin page (observe + operate)

`Admin → Storage Sync` (`/admin/storage_campaigns`,
`Admin::StorageCampaignsController` + `Admin_StorageCampaigns_IndexController`,
sidebar link in `admin/layout_controller.js`): current provider card,
active-campaign progress (files/bytes + per-status counts), latest failed
copies (company + StoredFile id only — never filenames/keys), and campaign
history. It also shows the deployment switch state
(`SYNC_TARGET_STORAGE_ENABLE`/`TARGET_STORAGE`) and warns when it does not
match the active campaign. The create panel (source derived server-side from
the running default; target from configured services) and the per-status
action buttons (start/pause/resume/retry-failed/begin-verification/audit/
begin-promotion/promote/mark-promoted/purge-old/rollback/cancel) drive the
lifecycle above via thin POSTs with the model's guard messages as 422
`errors`. Platform-staff
gated by `Admin::ApplicationController`. Like other admin console pages it
has no product-chatbot page doc (the corpus is company-sidebar-only per
`ai_stream/docs/chatbot/README.md`); its dictionary labels still flow into
the generated UI-labels doc.

### Personal data (mandatory gate per campaign)

StoredFiles can hold sensitive data (employee photos, tenant documents).
Copying to disk on own infrastructure adds no new recipient; copying to an
external provider (e.g. R2) is a new sub-processor and likely a cross-border
transfer — that decision must be made before such a campaign starts (see
`docs/PERSONAL_DATA_PROTECTION.md`). The ledger holds no filenames/content
(random keys, sizes, checksums) and is pruned on retention; hard delete
covers replica copies per the deletion paragraph above.

### Testing

- Models: `spec/models/storage_campaign_spec.rb` (single-active guard,
  transition gates, claim atomicity).
- Services/jobs: `spec/services/storage/{replica_sync,campaign_sweeper,promotion}_service_spec.rb`
  — real Disk→Disk copies against the `test`/`test_backup` services in
  `config/storage.yml`, byte-budget pacing, audit mismatch, full
  promote→soak→purge and rollback drills.
- Request/feature: `spec/requests/admin/storage_campaigns_controller_spec.rb`,
  `spec/features/admin/storage_campaigns/index_spec.rb` (sidebar link,
  progress render, create/start/cancel flows, verifying retry/re-audit
  buttons, no filename/key leakage, non-staff redirect).

---

*See also: `docs/MODEL_CALLBACKS.md` (Folder/StoredFile/company cascade),
`docs/AVATAR.md`, `docs/IMPORT.md`, `docs/SIDEBAR.md`, `docs/MODAL_PATTERN.md`,
`docs/API_ERROR_FORMAT.md`, `docs/CACHE.md` (`local_cache` tier),
`docs/ENVIRONMENT.md` (provider credentials), `docs/PERSONAL_DATA_PROTECTION.md`
(campaign target gate).*
