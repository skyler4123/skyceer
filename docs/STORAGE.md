# Storage (Folder + StoredFile)

> **Status**: Live v1. Company-scoped S3-like storage with daily credit billing
> above a free tier and a per-company hard quota (1 GB = 1024 MB). Roots act
> as buckets; files live only inside folders. Direct Rails upload/download;
> no BYOS yet.

## 1. Models

| Model | File | Key columns |
|-------|------|-------------|
| `Folder` | `app/models/folder.rb` | `company_id`, `parent_id` self-join, `name` unique per `[company_id, parent_id]` |
| `StoredFile` | `app/models/stored_file.rb` | `company_id`, `folder_id` required, `attachable_type/id` polymorphic (Invoice, Purchase, ...), `file_size`, `extension`, `content_type`, `has_one_attached :file` (+ a `:thumb` variant) |

- `Company` has `has_many :folders/:stored_files, dependent: :destroy`; resource
  names include `Folder`, `StoredFile` for ABAC assignment.
- `Import#folder_id` reuses this storage: each import owns a folder whose
  `StoredFile` is its uploaded CSV (see `docs/IMPORT.md`).
- `StoredFile#sync_file_metadata` (`before_save`) copies blob audit columns so
  billing can `SUM(file_size)` without touching blobs.
- `StoredFile#image?` / `#thumb_url` / `#preview_url` expose the `:thumb`
  (`STORAGE_THUMB_DIMENSIONS`, 320×320) and `:preview`
  (`STORAGE_PREVIEW_DIMENSIONS`, 1600×1600) variants used by the folder browser
  and the file detail page. Only `file_category(content_type) == :image` gets a
  preview URL; the URLs are representation redirects, so variants are processed
  lazily on first view and cached. Variants live beside the original in the same
  bucket and are purged with the blob (`dependent: :purge_later`), so deletion
  stays a hard delete.
- `Folder#prevent_destroy_if_not_empty` (`before_destroy`) blocks delete when
  children or files exist — metering stays honest.

## 2. Constants

In `config/initializers/constants.rb`:

- `ACCEPTABLE_STORED_FILE_TYPES` — image, txt/csv, pdf, doc/docx, xls/xlsx, zip/rar MIME allowlist.
- `STORED_FILE_MAX_SIZES_BY_TYPE` — `{ image: 10MB, pdf: 20MB, office: 20MB, text: 5MB, archive: 50MB }`.

Validation maps MIME → category (`image/`, `application/pdf`, text, archive,
else office) and rejects over-limit with `errors` array.

- `STORAGE_FREE_TIER_BYTES` (250 MB), `STORAGE_CREDITS_PER_GB_PER_DAY` (100),
  `STORAGE_SCANS_PER_DAY` (1) — storage billing knobs (§7).
- `STORAGE_QUOTA_ENABLED` (true), `STORAGE_QUOTA_LIMIT_BYTES` (1 GB) —
  per-company hard quota on `SUM(file_size)` (§7). **Unit definition for
  this app: 1 GB = 1024 MB** (binary units: 1 MB = 1024 × 1024 bytes,
  1 GB = 1,073,741,824 bytes — not decimal 1000-based units). The free
  tier above is in the same units.

## 3. Backend

Routes (`config/routes.rb` under `companies`):

- `resources :folders`
- `resources :stored_files { member get :download }`

Controllers (Shell-First, `errors` plural):

- `Companies::FoldersController` — index roots (plus `?parent_id=` children
  listing kept for API/deep-link use) + breadcrumbs, show subfolders + a page of
  files + `pagination` (`STORAGE_FILES_PER_PAGE`, `?page=N`; an out-of-range HTML
  page redirects to the last real page), create/update/destroy JSON.
- `Companies::StoredFilesController` — index `?folder_id=`, create multipart
  `{ stored_file: { folder_id, name?, file, attachable_type/id? } }`,
  download redirects to `rails_blob_path`, destroy purges via
  `dependent: :purge_later`.
- Policies `Companies::FoldersPolicy`, `Companies::StoredFilesPolicy`
  (`record.can?`); owner bypasses via `all/all`.
- Object storage is the `rustfs` S3 service in `config/storage.yml`
  (RustFS in development and production). It sets
  `request_checksum_calculation: when_required`: the AWS SDK's default
  (`when_supported`) adds a CRC32 checksum on top of ActiveStorage's
  `Content-MD5`, and strict S3-compatible stores (e.g. R2) reject that
  combination with `Aws::S3::Errors::InvalidRequest` ("You can only specify
  one non-default checksum at a time") while RustFS accepted it. The upload then fails
  *after* the DB rows commit, leaving a listed file whose object does not
  exist (download 404s). Do not remove that key. Any storage failure during
  `StoredFilesController#create` discards the just-committed `StoredFile`
  (`StoredFile#discard_failed_upload!`) and returns a 422 `errors` toast, so
  the folder never lists a file that has no object; retry the upload to
  store the file for real.

## 4. Frontend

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

## 5. Testing

- Models: `spec/models/folder_spec.rb`, `stored_file_spec.rb` — real
  `faker/files/*` uploads assert blob + `file_size` sync; `#image?`/`#thumb_url`
  (PNG representation URL, nil for text); failures assert no top-level files,
  cross-company folder, disallowed type, oversize via
  `STORED_FILE_MAX_SIZES_BY_TYPE`.
- Requests: `spec/requests/companies/folders_controller_spec.rb`,
  `stored_files_controller_spec.rb` — paired success + `errors`-key failures,
  `thumb_url`/`file_category`/`updated_at` on both formatters, `pagination`
  shape + per-page cap + non-numeric page fallback, download redirect,
  foreign-record 404s.
- Features: `spec/features/companies/folders/{index,show}_spec.rb` — Cards
  thumbnails + category icons, Card/List toggle persistence, escaping of markup
  names, no-extension files, thumbnail fallback, 24-file pagination, out-of-range
  redirect, drag-and-drop upload, empty states, panel fill.
- Billing: `spec/models/company_storage_usage_log_spec.rb`,
  `spec/services/storage/counter_service_spec.rb`,
  `spec/services/company_credit_deduction/storage_usage_service_spec.rb`,
  `spec/jobs/counter_usage_job_spec.rb`,
  `spec/features/companies/storage_billing/counter_usage_charge_spec.rb` —
  formula table (510 MB → 25), slot idempotency, suspended/system/no-wallet
  skips, job failure isolation, Usage page reflects the deduction.
- Quota: `spec/models/stored_file_spec.rb` (storage quota block:
  1 GB = 1024 MB constants, under/at/over limit, flag off, rename over
  limit), `spec/features/companies/folders/show_spec.rb` (quota toast +
  stays on page, fits, flag off), `spec/requests/companies/stored_files_controller_spec.rb`
  (422 `errors` plural over limit, 201 with flag off),
  `spec/services/imports/file_ingest_service_spec.rb` (import CSV rejected
  over quota).
- Run: `bin/parallel_rspec spec/models/folder_spec.rb spec/models/stored_file_spec.rb spec/requests/companies/folders_controller_spec.rb spec/requests/companies/stored_files_controller_spec.rb spec/features/companies/folders/index_spec.rb spec/features/companies/folders/show_spec.rb`

## 6. Storage Statistics page

Read-only company-wide overview of storage usage at
`GET /companies/:company_id/storage_statistics` — sidebar item
`storage_statistics` in the `storage` group, next to Folders.

### Backend

- `Companies::StorageStatisticsController#index` — Shell-First (HTML shell +
  JSON), payload cached in `Rails.sync_cache` under
  `CacheKeyService.company_storage_statistics(company_id)` with
  `CACHE_DEFAULT_EXPIRY` (1 hour). **No invalidation hooks** — after
  uploads/deletes the page keeps serving the cached numbers until the TTL
  passes; delete the key (`Rails.sync_cache.delete(CacheKeyService.company_storage_statistics(company_id))`)
  to refresh (the specs do exactly this).
- `Storage::StatisticsService.call(company:)` — aggregates the `StoredFile`
  audit columns only (`file_size`, `content_type`), never blobs. Buckets are
  the 5 upload categories (`STORED_FILE_MAX_SIZES_BY_TYPE.keys`: image, pdf,
  office, text, archive), zero-filled in that order; the MIME→bucket mapping
  lives in `StoredFile.file_category` (also drives `#max_size_for`).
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
  zeroed buckets, shell, 403 + `errors`, cached-then-cleared),
  `spec/features/companies/storage_statistics/index_spec.rb` (sidebar link,
  cards + charts, BE seeding + cache clear moves the charts, empty state).

## 7. Storage billing

- `CounterUsageJob` (`config/recurring.yml`, daily 03:00) →
  `Storage::CounterService.call(company:, usage_date:, scanned_at:, scan_index: 0)`:
  sums `StoredFiles.file_size` only (never blobs or variants), writes one
  `CompanyStorageUsageLog` per company/slot (the unique index makes a scan
  idempotent), and deducts via `CompanyCreditDeduction::StorageUsageService`
  (plan → promo → main + `record_credit_usage!`, drained hourly like any
  deduction).
- Formula: `due = excess_bytes × STORAGE_CREDITS_PER_GB_PER_DAY ÷ (1.gigabyte × STORAGE_SCANS_PER_DAY)`,
  integer-floored per scan (510 MB → 25 credits; the first credit appears at
  260.24 MB used). Log rows snapshot the free tier/rate/scans in force, so
  tuning constants never rewrites history; rate 0 disables deduction.
- Skips that still write the log with `credits_charged = 0`: suspended
  companies (`skip_reason: company_suspended` — no debt spiral while they
  cannot reach Storage to delete files), system companies, and missing wallet
  (`no_wallet`). Disabled companies sit outside `Company.for_background_jobs`
  and get no row.
- The Usage page renders the newest `STORAGE_HISTORY_LIMIT` scans in an
  always-visible **Storage Logs** card (no toggle), below the always-on
  Resource Logs card (`docs/CREDIT_DEDUCTION.md` §5.1).
- **Hard quota (enforcement, not charging)**: `StoredFile#within_storage_quota`
  (`validate …, on: :create`) rejects a new file when
  `SUM(file_size) + incoming blob byte_size > STORAGE_QUOTA_LIMIT_BYTES`
  (1 GB = 1024 MB per company; exactly at the limit is allowed) while
  `STORAGE_QUOTA_ENABLED` is true. One enforcement point covers folder
  uploads and import CSVs (both create `StoredFile` rows; imports destroy
  the previous source file first, so replacements net out). The rejection
  is a normal validation error — folder upload → 422 `errors` toast and
  the user stays on the page; import → `{success: false, errors: [...]}`.
  Renames, downloads, and deletes are never blocked (create-only), system
  companies are not exempt, and `STORAGE_QUOTA_ENABLED = false` restores
  pre-quota behavior. Bytes between the 250 MB free tier and the cap are
  still charged by the scan above — the quota never deducts. Not counted
  (same meter as billing/statistics): `:thumb`/`:preview` variant bytes
  and every non-`StoredFile` attachment (avatars, product images, …), so
  actual bucket bytes exceed the metered `SUM(file_size)`. Two
  concurrent uploads can race past the cap by at most one file (accepted;
  the folder UI uploads sequentially). Raise the cap by editing
  `STORAGE_QUOTA_LIMIT_BYTES` and redeploying.
- Dev seed (`Seed::StorageUsageService`, wired in `Seed::DemoService`): a
  "Storage Demo" folder whose files' metadata totals 510 MB (tiny placeholder
  blobs) plus 13 days of log history ending yesterday — including one
  suspended-skip row — with the wallet untouched and no row for today, so
  `CounterUsageJob` can be run live in dev. Dev/test only.
- This job is one of the two allowlisted wallet-deduction paths (the other is
  Resource Usage settlement; `docs/CREDIT_DEDUCTION.md`;
  `spec/services/credit_deduction_boundary_spec.rb`).

## 8. Non-goals (v1)

BYOS `CompanyStorage`, signed/indirect URLs, versioning, per-plan or
per-company quota tiers, quota warnings/progress UI — billing and the
1 GB hard quota above exist; the audit columns were built for them.

---

*See also: `docs/MODEL_CALLBACKS.md` (Folder/StoredFile), `docs/SIDEBAR.md`,
`docs/MODAL_PATTERN.md`, `docs/API_ERROR_FORMAT.md`, `docs/CACHE.md`
(`local_cache` tier).*
