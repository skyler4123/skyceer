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
| `StoredFile` | `app/models/stored_file.rb` | `company_id`, `folder_id` required, `attachable_type/id` polymorphic (optional), `attachment_name` owner slot (required when attachable is present), `file_size`, `extension`, `content_type`, per-provider `has_one_attached` (`:local_attachment`, `:amazon_attachment`, `:test_attachment`) behind the `#file` proxy (+ browser and slot variants on each) |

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
    destroyed; each StoredFile's blobs are purged through the per-provider
    attachments' `dependent: :purge_later` (see §10).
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
`:display`, `:card`, and `:full` variants on **each** per-provider attachment
(see §10). Variants are processed lazily; `StoredFile#variant_url(name)`
returns a representation redirect path (or `nil` for non-images / failures)
**without** calling `.processed`. `display_url`, `thumb_url`, `preview_url`,
and `download_url(disposition: "attachment")` wrap the routes through the
`#file` proxy. Variants live beside the original in the same bucket and are
purged with the blob, so deletion stays a hard delete.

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
- The default provider is `:local` in development and production (the
  effective final `config.active_storage.service` line in each environment
  file — do not re-add a service in the second configure block, it would
  silently override). The `amazon` S3 service in `config/storage.yml`
  (RustFS locally, Cloudflare R2 in production) is the second active
  provider in development and the future production switch target (§10).
  It sets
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
deduction — audit columns exist so charging can sum later.

## 10. Multi-provider replication (primary + replicas)

One `StoredFile` row can hold a copy of its file on every **active**
provider, so the default provider can be switched later (e.g. VPS disk →
Amazon S3) by backfilling copies and flipping config — no data migration.

### Model

- Declared attachments (explicit macros, no metaprogramming; variants on
  each): `:local_attachment` (`service: :local`), `:amazon_attachment`
  (`service: :amazon`), `:test_attachment` (`service: :test`, specs only).
  google/microsoft get a declaration + `config/storage.yml` entry + service
  gem (`google-cloud-storage` / `azure-storage-blob`, not in the bundle
  yet) together when activated — Rails refuses to declare an attachment
  for an unconfigured service, so activation cannot happen by constants
  alone.
- `#file` is a hand-written proxy (getter + writer): the current default
  provider's attachment if attached → the fallback provider's if set and
  attached → any attached copy in preference order → the default's
  (unattached, for writes). All existing `.file` callers (AttachService,
  folder upload/download, import ingest, validations, variant/download
  URLs, the `file:` constructor attribute) are unchanged.
- Each provider copy is its own blob (own `key`, same checksum/metadata,
  its own `service_name`), so purging one provider never touches another.
  Destroying a `StoredFile` purges every copy (`dependent: :purge_later`
  on each attachment) — hard delete in every provider at once.

### Configuration (`config/initializers/constants.rb`)

`STORED_FILE_PROVIDER_CONFIG` per environment, resolved into
`STORED_FILE_ACTIVE_PROVIDERS` / `STORED_FILE_FALLBACK_PROVIDER`
(unknown envs fall back to the production entry):

| Env | Default (`config.active_storage.service`) | Active | Fallback |
|---|---|---|---|
| production (launch) | `:local` | `[:local]` | `nil` |
| development | `:local` | `[:local, :amazon]` | `:local` |
| test | `:test` | `[:test]` | `nil` |

Invariants (spec-enforced in `spec/models/stored_file_spec.rb`): the
default provider is always in the active list; the fallback is `nil` or in
the active list. Fallback is only meaningful during a switch window.
Multi-write mode is simply `active.size >= 2`; a single-entry list is the
normal steady state and replication no-ops.

### Replication

- `after_commit on: :create` (only when >1 active provider) enqueues
  `Storage::ReplicaJob` (`storage_replication` queue, retries with
  backoff). It delegates to `StoredFile#replicate_missing_providers!`:
  streams the source copy via Tempfile to each missing provider, creates +
  uploads + attaches a new blob there; re-runs are idempotent, and an
  attachment whose object was deleted externally is re-uploaded under the
  same blob/key. The active list is re-read at perform time, so a provider
  removed while jobs were queued is skipped. Logs record ids/provider
  only — never filenames (personal data).
- Variants are **not** copied; they regenerate lazily in whichever
  provider `#file` resolves to.

### Ops class methods (BootTask/console)

- `StoredFile.enqueue_missing_replicas` — enqueues
  `Storage::ReplicaBackfillJob` and returns immediately. **This is the
  BootTask-safe entry point:** a BootTask block may call it (boot only
  enqueues; copying happens in workers), but must never copy inline (see
  `docs/BOOT_TASKS.md`).
- `StoredFile.backfill_missing_replicas` — synchronous, console/rake only.
- `StoredFile.missing_replica_count(provider)` — the switch gate: must be
  0 before flipping the default / purging the old provider.
- `StoredFile.replication_status(provider)` — sync progress for one
  provider: `total_files`, `copied_files`, `missing_files`,
  `percent_copied`, `records_per_minute`, and
  `estimated_minutes_remaining` at the current pace (computed on demand
  from attachment presence). Per record: `record.replication_status`
  (`present_providers` / `missing_providers`) and
  `record.replication_complete?`.
- `StoredFile.purge_provider(provider)` — destroys that provider's
  attachments everywhere (blobs purge via the purge queue), `StoredFile`
  rows untouched. Refuses the default, the fallback, any still-active
  provider, and undeclared providers.

Inspect state in a runner: print `STORED_FILE_ACTIVE_PROVIDERS` /
`STORED_FILE_FALLBACK_PROVIDER`, or call
`StoredFile.replication_status(:amazon)`.

### Backfill pacing

`Storage::ReplicaBackfillJob` does **not** enqueue every incomplete
record at once. Each run enqueues replica jobs for the next
`STORAGE_REPLICATION_RECORDS_PER_MINUTE` incomplete records after an id
cursor (default 100, env/credential-tunable via `resolve_env` in
`config/initializers/constants.rb`), then reschedules itself after a
minute with the advanced cursor; a short batch ends the sweep. This is
the speed knob for a large switch — e.g. 40 TB at ~10 MB average file
size is ~4M files ≈ 46 records/min for a 60-day sync; at ~1 MB average
it is ~463/min. Tune from `replication_status`'s
`estimated_minutes_remaining`. Pausing = delete the scheduled backfill
job in Solid Queue (no new batch is scheduled); resuming =
`StoredFile.enqueue_missing_replicas` again (records whose earlier
replica jobs failed permanently are picked up by that next sweep).
Live jobs from new uploads are not paced. All replication jobs (live,
backfill batches, and the backfill loop itself) enqueue at the lowest
project priority tier, `JOB_PRIORITIES[:background]` (100) — copies only
run when no normal-priority work is pending; reads are unaffected (the
`#file` proxy serves primary/fallback). Note the sustained rate is
the pacing budget: workers may burst through one minute's batch quickly
(all queues share the `config/queue.yml` worker pool).

### Provider-switch runbook

Launch state needs none of this: the app is pre-release, so launch =
deploy, wipe DB + storage, reseed (no legacy `file` rows exist to migrate).
For a **future** switch (e.g. production local → amazon):

1. **Personal-data gate first** (`docs/PERSONAL_DATA_PROTECTION.md`):
   record recipient/region (bucket `skyceer-production`, us-east-1),
   consent basis, and the hard-delete path before adding a cloud provider
   in production. STOP-and-ask if unresolved.
2. Add `:amazon` to production `active` (fallback stays `nil`), deploy.
   New files dual-write (async); add a dated BootTask
   (`envs: [:production]`) calling `StoredFile.enqueue_missing_replicas`,
   deploy, remove the BootTask line once enqueued. Backfill is paced by
   `STORAGE_REPLICATION_RECORDS_PER_MINUTE` (see "Backfill pacing") and
   may take weeks/months at large scale — that is expected; monitor
   `StoredFile.replication_status(:amazon)` (missing count + ETA) toward
   0, raising the pace via ENV if the window requires it.
3. At ~0, flip production default to `:amazon` **and** set fallback
   `:local` in the same deploy. Reads serve from amazon where the copy
   exists, local otherwise; replica jobs finish the remainder and are
   symmetric (they also keep local copies current while it stays active).
4. Keep `[:local, :amazon]` for a soak period. Then remove `:local` from
   `active` and set fallback `nil` (one deploy), then purge old copies
   (dated BootTask or console: `StoredFile.purge_provider(:local)`).
5. Optional later deploy: drop the `:local_attachment` declaration and
   the `local:` entry in `config/storage.yml`.

### Testing

- `spec/models/stored_file_spec.rb` — proxy resolution (default/fallback/
  any/write paths, `file:` attribute), provider-config invariants, create
  callback enqueue gating, `replication_status` APIs.
- `spec/jobs/storage/replica_job_spec.rb` — copy correctness (checksum/
  content), idempotency, missing-object repair, per-provider failure
  isolation, stale-provider skip, `purge_provider` guards+effect.
- `spec/jobs/storage/replica_backfill_job_spec.rb` — enqueues at most the
  per-minute pace, reschedules from the cursor, stops on a short batch,
  never enqueues complete records.
- `spec/features/companies/stored_files/replication_spec.rb` — folder UI
  upload → replica copy exists → download page resolves → delete purges
  both copies.

---

*See also: `docs/MODEL_CALLBACKS.md` (Folder/StoredFile/company cascade),
`docs/AVATAR.md`, `docs/IMPORT.md`, `docs/SIDEBAR.md`, `docs/MODAL_PATTERN.md`,
`docs/API_ERROR_FORMAT.md`, `docs/CACHE.md` (`local_cache` tier).*
