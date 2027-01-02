# Agent Guidelines

## Working Mode (mandatory — overrides conflicting skill/workflow guidance)

- **Work on the current branch, in the current working directory.** Never create a new branch or worktree, and never move the session elsewhere, unless the user explicitly asks for it.
- **Default to native (inline) execution.** Never dispatch subagents — for implementation, review, or anything else — unless the user explicitly asks for subagent mode.
- **Run tests with `bin/parallel_rspec`** (single-process debugging/§7 via `bin/rspec`; DB reset via `bin/parallel_reset`). Specs run inside Docker (`parallel_rspec -n 12` by default via `docker-compose.test.yml`); never run `rspec`/`parallel_rspec` on the host. See `docs/PARALLEL_TESTS.md` — it also has the setup-before-dev checklist and dev-compose start commands.
- **Plan multi-step work before coding.** Any feature or refactor that touches more than a trivial change starts from `docs/PLAN_TEMPLATE.md`. Keep the plan self-contained and update it when decisions change. For UI-heavy work, read `docs/AGENT_PLAYBOOK.md` first.
- These rules take precedence over any installed skill/workflow guidance (e.g. superpowers) that says otherwise.

## Personal data protection (mandatory — Vietnam Law 91/2025/QH15)

Read `docs/PERSONAL_DATA_PROTECTION.md` **before coding** any feature that collects, stores, displays, exports, searches, logs, deletes, or sends personal data — including new fields/dynamic properties, import/export, consent/onboarding steps, permission changes on personal data, deletion or tenant-cancellation flows, seed/fixture data, and any new AI/third-party recipient.

- Answer in the plan/PR: data class (basic/sensitive), the platform's role (Controller vs Processor), consent basis, who may see it (least-privilege ABAC), every recipient and its location (cross-border = transfer), and the retention/**hard-delete** path including search indexes, backups, and exports. Soft delete alone is not erasure.
- **STOP and ask the user before proceeding** when sensitive data (CCCD, salary, bank, health, biometric, precise location), a new external/AI sub-processor or cross-border transfer, consent handling, erasure/retention behaviour, or subject-rights handling is involved and unresolved. Do not guess — the user is in Vietnam and does not want legal trouble in any case.
- **Never:** real personal data in seeds/specs/fixtures/logs/screenshots; pre-ticked, bundled, or silence-as-consent UI; consent with no verifiable record; identifiable PII sent to an LLM/third party outside the doc's conditions (minimize/anonymize, no training use); new “keep forever” copies of personal data without a deletion path.

## Chatbot docs follow the feature (mandatory)

`ai_stream/docs/chatbot/` is the only source the product chatbot answers from. A doc that describes an old screen is a wrong answer, not a missing one.

- **Same change, same work item.** Any change that alters what a user sees or can do on a page — a label, button, destination, rule, permission, error message, empty state, or mobile parity — updates that page's doc in `ai_stream/docs/chatbot/pages/**` before the task is called done.
- **Find the doc by screen.** Run `bin/chatbot_docs_for <changed path>...` (or `--changed`) to map the files you touched to page ids and doc files. If a screen has no mapping, add one to `ai_stream/docs/chatbot/_meta/sources.yml` in the same change.
- **Bump `last_verified`** in the doc front matter to the change date.
- **Regenerate what is derived:** label change → `bin/build_chatbot_labels`; FAQ copy → `bin/build_chatbot_faq`; sidebar, route, console, or mobile change → `bin/build_chatbot_index`.
- **Bump the corpus version.** Any change that adds, edits, regenerates, or deletes an ingested file under `ai_stream/docs/chatbot/` increments the `version` field in `ai_stream/docs/chatbot/_meta/ingest.yml` by 1 — one bump per work item, not per file. Ingested files are the `include` list in that same file: the `00`–`04` root docs, page docs, FAQ, concepts, tasks, errors, mobile, consoles, and coming-soon. `_meta/` and the chatbot README are not ingested and need no bump. This number is the corpus marker the admin AI Providers page shows for the deploy. There is no automated guard yet: the agent is responsible, and a forgotten human bump is accepted.
- **Definition of done:** `bin/check_chatbot_docs --strict --verify-index` passes, the corpus version was bumped when an ingested file changed, and the doc's claims still match the code. A passing request or model spec does not prove this.
- **Not user-visible?** Refactors, query tuning, and internal renames need no doc change — say so instead of silently skipping.

## UI/UX Golden Rules (mandatory for UI refactors)

- **Hide the machinery.** Never show raw keys (`property_string_1`, `extra_123`), internal IDs, or raw JSON in a user-facing form. Show meaning, not storage.
- **Type-first creation.** Ask what the data means — Text, Whole number, Decimal, Yes/No, Date & time, Choice list — and assign storage slots automatically. Users pick types, not column names.
- **One owner per concept.** A label, type, or layout setting has one home. If another page owns it, render it read-only with a source badge and a link; do not compete for the same value.
- **Progressive disclosure.** Keep rows scannable with a summary; put complex configuration in an expandable panel below the row. Never put ten controls in one table cell.
- **Explain every control.** Add a help card, tooltips, examples, empty states, disabled reasons, and consequences (Save, delete, Active, what data remains).
- **Explicit actions.** A select must not auto-add or auto-submit on change. Use a clear Add button and an explicit Save. State that nothing is saved until Save.
- **Validate before native submit.** Mirror server rules on the client, show a toast and focus the first invalid field, and never let a predictable validation error redirect away and destroy edits.
- **Protect structural data.** Block removing required fields, warn that deleting a config does not delete underlying data, and separate “remove from this view” from “delete the data”.
- **Reuse shared domain helpers and the dictionary.** One source of truth for type labels, names, summaries, and options. Every new user-facing string gets a `translate()` entry; no duplicated maps or hardcoded copy.
- **Feature specs are the proof.** Run feature → model → request, then `bin/rubocop`, `bin/check_colors --strict`, and `bin/brakeman`.
- **Keep it simple.** Fewer columns, fewer controls, clear labels, one obvious next action. Prefer up/down buttons over drag-and-drop and icons + text over icon-only actions.

## Doc Map — read before you code (mandatory)

This file and `README.md` are always in context. Everything in `docs/` is on-demand: when your task matches a row, **read the doc before writing code**. The one-line "why" is usable alone; the doc has the exact contract.

### Working method (plans, UI refactors)

| When your task involves… | Read first |
|---|---|
| Planning a multi-step feature or refactor | `docs/PLAN_TEMPLATE.md` — copy the skeleton; keep the plan self-contained and executable by a fresh session |
| Renaming the project, brand, or infrastructure identifiers | `docs/MIGRATION_SKYCOM_TO_SKYCEER.md` — old→new mapping, fresh-start runbook, production checklist |
| Deciding what an Operation page still needs | `docs/business_analysis/README.md` — per-page control inventory, numbers, gaps, and BA decisions |
| Any multi-step UI refactor, complex settings page, or UX rethink | `docs/AGENT_PLAYBOOK.md` — understanding, planning, UI/UX rules, frontend/backend mechanics, definition of done |

### Contracts (backend responses, shared conventions)

| When your task involves… | Read first |
|---|---|
| Returning JSON from any controller/service action, success or failure | `docs/API_ERROR_FORMAT.md` — failures **must** be `{ errors: [...] }` (plural array) with `:unprocessable_content`; singular `error:` breaks the frontend toast |
| Adding an app-wide constant | `docs/CONSTANTS.md` — belongs in `config/initializers/constants.rb`, never hardcoded inline |
| Reading or adding an environment variable / credential | `docs/ENVIRONMENT.md` — declare once in `config/initializers/constants.rb`; precedence is ENV > `Rails.application.credentials` > default in every environment; topology lives in credentials (service names), never read `ENV` in app code |
| Touching counters or cached state (Kredis) | `docs/KREDIS.md` — owning model wraps storage behind domain-named methods; never low-level `Kredis.redis` in services/controllers/jobs |
| Adding a jsonb-backed model attribute | `docs/STORE_ACCESSOR.md` — `store_accessor` convention, not a separate column |
| Creating or restructuring `app/models/*.rb` | `docs/MODEL_STRUCTURE.md` — canonical section order |
| Adding or modifying model/concern callbacks | `docs/MODEL_CALLBACKS.md` — callback reference |
| Conflicting migrations after a merge | `docs/MERGE_MIGRATIONS.md` — merge-migration procedure |
| Writing or running any spec | `docs/PARALLEL_TESTS.md` (runners: `bin/parallel_rspec` = Docker `parallel_rspec -n 12`, `bin/rspec` single-process for §7/debugging, `bin/parallel_reset` for DB reset) + `docs/TEST_PRIORITY.md` (priority: feature > model > request); feature specs also need `docs/FLAKY_TESTS.md` (never `sleep`) |

### Money, stock, orders (absolute rules)

| When your task involves… | Read first |
|---|---|
| Moving money (invoice, payment, credit, discount, stock) | `docs/MONEY_FLOW.md` — absolute rules + the two money vocabularies |
| Inventory quantities | `docs/STOCK.md` — two numbers + hot counter, single write path, immutable tenets |
| Discounts or promos | `docs/DISCOUNTS.md` — engine + why invoice price is reduced at creation |
| Spending or deducting company credits | `docs/CREDIT_DEDUCTION.md` — Resource Usage (credit_cache + 5-min settlement) vs Storage Usage + wallet seeding in tests |
| Payment methods, branch/company scoping | `docs/PAYMENT_METHODS.md` — two levels + tenant derivation |
| POS checkout / retail cashier flow | `docs/ORDER_PROCESSING_V1.md` — pipeline: FE controller → services → job → Kredis |
| Buy/approval/state-machine processes | `docs/PURCHASE_WORKFLOW.md` — `Workflows::AdvanceService` + ABAC + category bridge |
| QR codes | `docs/QR_CODE.md` — `renderQrCode` helper |
| The events domain | `docs/EVENTS.md` — schema, endpoints, seeding (§7 lists what is not built yet) |
| Credit/usage-tracking tables | `docs/ATOMIC_PURPOSE.md` — atomic purpose pattern + hot-path rule |
| Employee KPI scores, KPI configs, employee attribution | `docs/KPI.md` — metric registry, scoring, periods, ABAC |

### Auth & tenancy

| When your task involves… | Read first |
|---|---|
| Sign-in, sessions, tokens, invalidation | `docs/AUTHENTICATION.md` — request flow + session lifecycle |
| Permissions, roles, policies | `docs/ABAC.md` — matcher logic + backend implementation requirements |
| System companies / multi-tenancy | `docs/SYSTEM_COMPANY.md` — why they exist + security model |

### Personal data & privacy

| When your task involves… | Read first |
|---|---|
| Personal data in any form — collecting/displaying/exporting/searching/logging/deleting it, consent or onboarding steps, CCCD/salary/bank/health/biometric/location data, employee departure or tenant cancellation, or sending data to any AI/third-party recipient | `docs/PERSONAL_DATA_PROTECTION.md` — **mandatory read + STOP gate** (classify basic/sensitive, Controller vs Processor, consent, cross-border/sub-processors, hard delete); see “Personal data protection” above |

### Frontend (README §§0–6 are always loaded; these cover one system each)

| When your task involves… | Read first |
|---|---|
| Any modal (create / edit / show) | `docs/MODAL_PATTERN.md` — index action + modal controller + `form()` helper |
| Index/table pages with filtering or dynamic properties | `docs/DYNAMIC_TABLE.md` — three resolutions + category filtering + rollout recipe |
| Model-calculated index columns (`Product#quantity`, etc.) | `docs/COMPUTED_COLUMNS.md` — model registry, TableConfig/PropertyMapping catalogs, editor/table behavior, extension recipe |
| Adding a new Operation page / `operation_type` (web + mobile) | `docs/OPERATION_PAGES.md` — end-to-end guide: design intake, real data, backend, web, mobile, exact-value feature tests, DoD; `docs/OPERATIONS.md` — domain, catalog, appointments, seeding |
| Resource dashboard pages | `docs/DASHBOARD_PATTERN.md` — backend implementation, no hardcoded paths |
| Page help panel (info icon after a page title) | `docs/PAGE_HELP.md` — `pageHelp(key)` registry, copy budget, click/Esc/focus behavior, adoption recipe |
| Sidebar items, settings, Quick Links groups | `docs/SIDEBAR.md` |
| Marketing homepage, sign-in/up, company page | `docs/HOMEPAGE.md` — caching contract + SEO rules, read before touching |
| Semantic colors, Tailwind classes, dark mode, mobile layout | `docs/STYLING_GUIDELINES.md` |
| Any `/mobile/*` page, mobile controller, or Android shell work | `docs/MOBILE.md` — implementation contract; `docs/MOBILE_FEATURE_MATRIX.md` — web parity, backlog, native audit |
| Any date/time display, formatting, or date-time input | `docs/TIME_DISPLAY.md` — UTC wire, Branch/Warehouse clock on operation pages, Company clock elsewhere, Admin UTC; the helper API and banned patterns |
| User-facing strings or translations | `docs/LANGUAGE.md` — **mandatory**: `translate()` usage + dictionary entries in `app/javascript/controllers/helpers/dictionary.js` |
| User avatars | `docs/AVATAR.md` — helper + controller + concerns |
| Dynamic property slot validation | `docs/PROPERTY_SLOT_VALIDATION.md` — built-in column limits + affected models |
| Category-bound dynamic properties | `docs/CATEGORY_DYNAMIC_SCHEMA.md` — three-table runtime merge |
| Addresses | `docs/ADDRESS.md` — fingerprint dedup + immutable record pattern |
| HR module (tables, resolution engine, permission matrix) | `docs/HR.md` |
| Exams (question bank, assignments, attempts, grading, summaries) | `docs/EXAMS.md` |
| Per-domain details on Employee/Customer (profiles, personas, histories) | `docs/PROFILE_SUBPROFILE.md` — Profile/SubProfile buckets (full-dynamic resources), not new base-table columns |

### Platform

| When your task involves… | Read first |
|---|---|
| Server- or browser-side caching | `docs/CACHE.md` — `ram_cache` / `local_cache` / `sync_cache` / `global_cache` tiers + client cache + **cache key catalog (§7)** |
| Realtime updates | `docs/WEBSOCKET.md` — channel naming + event protocol + add-new-event recipe |
| User-prepared CSV import | `docs/IMPORT.md` — allowlist, exact header contract, full-file dry run, run/rollback |
| Search | `docs/MEILISEARCH.md` — sync architecture + making a model searchable |
| External API integration (dev/test) | `docs/MOCK_API.md` — mock server routes + add-new-API template |
| Seeing sent email in dev (Mailpit inbox, `/rails/mailers` previews) | `docs/EMAIL_PREVIEW.md` — dev-only compose service + preview fixtures; production SMTP is separate/unset |
| Calling a third-party AI provider (Gemini, future clouds) | `docs/AI_PROVIDERS.md` — plain-service contract (`call`, `mine`), credentials, adding a provider, admin status page |
| AI Assistant → Chat, the Go SSE streamer, or phase 2 RAG | `docs/AI_CHAT.md` — Rails token/internal config, Go SSE contract, deep-chat handler, deferred RAG checklist |
| Backlog / future work | `docs/TODO.md` — performance backlog conventions + payroll client-calculation tasks |
| Dev environment on an immutable OS | `docs/IMMUTABLE_OS_SETUP.md` — distrobox + docker + VS Code; install every tool in the box so `localhost` is the only dev host |
| Re-enabling Lograge / OpenTelemetry (removed 2026-11-28) | `docs/OBSERVABILITY.md` — verbatim restore recipe, partial restores, verification |
| URL/controller structure, Stimulus naming, mandatory table fields | `docs/ARCHITECTURE_GUIDES.md` — technical standards incl. system-fields block |
| A new resource type or pairwise join | `docs/RESOURCES.md` — gem/system/managed/appointment catalog + atomic-pair recipe |
| Company seeding, init, or enrich flow | `docs/INIT_AND_ENRICH.md` |
| One-off tasks that run once on web boot | `docs/BOOT_TASKS.md` — `after_initialize` registry in `config/initializers/boot_tasks.rb`, `boot_tasks` claim ledger, rename-to-rerun |
| Answering an end-user where/what/how question, or changing the product chatbot corpus | `ai_stream/docs/chatbot/README.md` — sidebar-only contract, page doc contract, generators, and `bin/check_chatbot_docs` |

## Quick Commands
- `bin/dev` - Start dev stack in Docker (`docker compose up`; exports the dev key)
- `bin/resetdb` - Drop + create + migrate dev DBs (schema only, Docker; web service not needed)
- `bin/seed` - Seed demo data only (Docker; run `bin/resetdb` first on a fresh volume)
- `bin/rubocop` - Lint Ruby code
- `bin/check_colors --strict` - Reject raw Tailwind palette classes (semantic tokens only)
- `bin/check_env` - Reject raw ENV reads outside `config/initializers/constants.rb` (see `docs/ENVIRONMENT.md`)
- `bin/check_time` - Reject browser-clock / raw-ISO time display in Stimulus controllers (see `docs/TIME_DISPLAY.md`)
- `bin/brakeman` - Security scan
- `bin/rails` - Standard Rails commands
- `bin/parallel_rspec [paths]` - Run tests in Docker (parallel, 12 workers, via `docker-compose.test.yml`). `bin/rspec <file>` for single-process runs; `bin/parallel_reset` to drop/create/load_schema/migrate the test DBs. See `docs/PARALLEL_TESTS.md`.

## Pre-Commit Checklist
- **Personal data (mandatory)** — if the change touches personal data in any form (see “Personal data protection” above), the STOP-gate questions are answered in the plan/PR and `docs/PERSONAL_DATA_PROTECTION.md` was read before coding; no real PII in seeds/specs/logs, no bundled/pre-ticked consent, deletion means hard delete across DB/index/backups where required.
- **Credit deduction has exactly two wallet-OUT paths** — storage rent (`CounterUsageJob` → `Storage::CounterService` → `StorageUsageService`, live daily) and Resource Usage settlement (`CompanyResourceUsageSettlementJob` → `ResourceSettlementService` → `BaseService.deduct_amount`, every 5 min). Never call `CompanyCreditDeduction::*` deduction entry points, `CompanyWallet#deduct_from!`, or `Company#record_credit_usage!` anywhere else (jobs/imports/seeds/migrations). Record creation charges *pending* via the `ResourceUsageChargeable` `after_commit` callback on any path (incl. suspended companies — friendly policy); imports bulk-charge once via `ResourceUsageService.charge_bulk`. Page access is free. All prices/intervals are constants (`RESOURCE_USAGE_RATES`, `RESOURCE_USAGE_SETTLEMENT_*`). See `docs/CREDIT_DEDUCTION.md`.
- **Update** `docs/MODEL_CALLBACKS.md` if model/concern callbacks were added or modified
- **Recurring jobs** — every entry in `config/recurring.yml` (in the `default:` block and any environment-only blocks) needs a `# Purpose:` comment directly above it saying what the job does and why it runs on that schedule; add the comment in the same change that adds the job (the file header states the same convention where editors see it).
- **Chatbot corpus** — any user-visible change updates its page doc; see “Chatbot docs follow the feature” above, bump `version` in `ai_stream/docs/chatbot/_meta/ingest.yml` when an ingested file changed, then run `bin/check_chatbot_docs --strict`.
- **Constants** — All app-wide constants must be in `config/initializers/constants.rb`, never hardcoded inline. See `docs/CONSTANTS.md`.
- **Environment variables** — Declare every env-backed value once in `config/initializers/constants.rb` through `resolve_env.("NAME", default)` (`ENV` → credentials → default, every environment). Consumers use only the constant. Run `bin/check_env`. See `docs/ENVIRONMENT.md`.
- **Client cache** — If any mutation affects data stored in `currentCompany()` (branches, roles, categories, permissions, features, etc.), call `clearClientCacheAndReload()` after the server confirms the change, OR call `clearClientCache()` followed by a page reload.
- **Language (mandatory)** — Every new or changed user-facing string must be added to `app/javascript/controllers/helpers/dictionary.js` with an `es`, `fr`, `id`, and `vi` translation. Canonical order is `en, es, fr, id, vi` — Vietnamese last (see `docs/LANGUAGE.md` §3). Missing entries break `translate()` output.
- **Metadata editing** — Never edit JSON/metadata through a textarea in a user-facing form. Give every editable metadata key its own typed input (text, number, select, checkbox, …) and preserve keys the form does not own. See "Metadata & JSON editing" below.
- **Time display (mandatory)** — UTC is the only wire format. Operation pages render the Branch/Warehouse clock, company pages the Company clock, admin UTC. Use `Helpers.locationTime` / `Helpers.companyTime` / `Helpers.utcTime` / `Helpers.dateOnly`; never `toLocaleString()` or raw ISO. `bin/check_time` enforces this. See `docs/TIME_DISPLAY.md`.
- **Semantic colors (mandatory)** — Use only the semantic tokens (`bg-card`, `text-foreground`, `text-muted-foreground`, `border-line`, `bg-primary`, `text-danger`, …). Never raw palette classes (`bg-white`, `text-slate-500`, `border-slate-200`, `text-white`) and never `dark:` on a themed color — the CSS variable switches itself. `bin/check_colors --strict` enforces this. See `docs/STYLING_GUIDELINES.md`.
- **Dark mode & grouping** — Every UI group (title+value, card, dropdown, table, section) must have a border (`border border-line`) or distinct background (`bg-card` / `bg-muted`). One class covers both modes; do not add `dark:` variants. See `docs/STYLING_GUIDELINES.md` §3 and §5.
- **BE↔FE link** — When you add, remove, or change an endpoint, update the file-header link comments in **both** the BE controller (`Serves Stimulus:`) and the FE Stimulus controller (`Depends on BE:` / `Endpoints:`). See the template in `V1Controller`, `OrdersController`, `PagesController`, `MockQrGatewayController`, `RetailCashierController`. Links are living — remove stale pairs, add new ones per feature.
- **Test priority** — Verify feature tests for the touched area are green before declaring work complete; request/model specs alone are insufficient. See `docs/TEST_PRIORITY.md`.

## Architecture
- **Type**: Rails 8+ multi-tenant platform with Hybrid SPA (Stimulus + Tailwind)
- **Data Flow**: JSON API, avoid server-side HTML partials
- **Frontend**: Importmap (no node_modules), ES6 template literals in `contentHTML()`

## Critical Conventions

### Rails Controllers
- Nested route naming: `/companies/:company_id/employees` → `Companies::EmployeesController`
- Use `find_by!`/`find!` when record must exist

### JavaScript
- **ALWAYS** use `window.Helpers.fetchJson()` and `Helpers.form()` — never native `fetch()` or `<form>` tags
- Controllers: `app/javascript/controllers/companies/employees/index_controller.js` → `Companies_Employees_IndexController`
- Import via importmap name: `import Controller from "controllers/companies/layout_controller"` (not relative path)
- Use JSDoc types from `app/javascript/types.js`

### Forms & AJAX
- Input names must use bracket notation: `name="employee[email]"` (required for Rails strong params nesting)
- Use `Helpers.form()` for the `<form>` wrapper (handles CSRF + method spoofing) with `data-action="submit-><identifier>#handleSubmit"` in `attributes`
- Each controller owns `handleSubmit(event)`: `preventDefault` → `FormData` reads → `fetchJson` → `toast` / `closeModal()` / `reloadThenToast()`. There is no central form controller and no `form:success` event
- **API Errors** — Backend must return `errors` (plural array) key, never `error` (singular). See `docs/API_ERROR_FORMAT.md`.
- **Toast messages** — Never use generic hardcoded messages. Always use the server's response (e.g., `response.message` for success, `error.errors` for failure). The message must describe the exact action completed so the client knows what happened. Prefer messages returned from the Backend (BE).

### Metadata & JSON editing
- **Never** expose a raw JSON textarea in a user-facing create/edit form. Give every editable metadata key its own typed input (text, number, select, checkbox, …) with a label and validation, so users click instead of writing JSON.
- Preserve metadata keys the form does not own — load the existing hash and replace only the edited keys on save.
- Raw JSON `<pre>` blocks belong on developer/debug surfaces only, not normal detail pages.
- Existing JSON textareas outside this feature area are grandfathered until their feature is next touched — do not refactor unrelated code just for this rule.

## Database
- Check `db/schema.rb` first for columns/indexes
- **Pre-release — never backfill data (mandatory while unreleased).** The app has not been released yet, so there is no production data to preserve. Do NOT add data migrations, backfill tasks, or one-off data-transform code to populate/transform existing rows. Use schema-only migrations and reset + reseed instead (`bin/resetdb` + `bin/seed` for dev, `bin/parallel_reset` for tests); editing or folding unreleased migrations is fine because every DB is resettable. Migrations that drop/replace stored data carry the header `# Pre-release: no backfill; databases are dropped and reseeded.` (precedent: `20261217000001_remove_personal_columns_from_users`). Prefer lazy normalization on next save or seed changes for config-shaped data. Revisit/remove this rule at first production release.
- Use `includes`/`eager_load`/`preload` to prevent N+1
- **Text search is Meilisearch-only (mandatory)** — Never use SQL `LIKE`/`ILIKE`/`sanitize_sql_like` to search text (names, codes, emails, descriptions, property slots). Use `Model.ms_raw_search` or a `DynamicSearch::BaseQueryService` subclass. The DB is only for exact lookups (primary key, foreign key, unique code). If a column is missing from the index, add it to `DynamicSearchConcern`/the model's search concern and reindex. See `docs/MEILISEARCH.md`.

## Testing
- **ALWAYS** `bin/parallel_rspec [paths]` — `parallel_rspec -n 12` inside Docker via `docker-compose.yml` + `docker-compose.test.yml`. Never run `rspec`/`parallel_rspec` on the host (host Rails is retired; credentials use service names). Single-process verification/debug also goes through the container: `bin/rspec <file>`. `docker-compose.rspec-test.yml` is CI-only — never use it locally. See `docs/PARALLEL_TESTS.md` (§4 has the setup → dev-start → parallel → single-rspec workflows).
- Docs keep `bundle exec rspec ...` as source of truth (runner-swappable) — that does not change what the agent runs.
- `bin/parallel_rspec` prepares parallel worker DBs automatically on first use — setup is unbounded (gem default = processor count; probes primary + queue DBs) and the `-n 12` worker count is chosen at run time (`bin/rspec` likewise prepares the unnumbered `skyceer_test`/`queue_test`). Manual reset only on migration drift: `bin/parallel_reset` (drop → create → load_schema → migrate). See `docs/PARALLEL_TESTS.md` §3.
- **Paired success + failure cases** — Write specs as normal, but prefer paired `it` blocks per behavior where a failure branch exists: one success `it` asserting the expected data, one failure `it` asserting the failure contract (`{ success: false, errors: [...] }` / `not_to be_valid` / non-2xx + `errors` key) plus no unwanted side-effect. Canonical example: `spec/services/discounts/apply_service_spec.rb` (1 success `reserves...` + 7 `fails...` its). Skip the failure `it` only when no failure branch exists — don't invent artificial failures.
- **Test priority (absolute)** — Feature (system) tests are the most important; model tests are second; request specs are least. A passing request spec does NOT count as proof: if a request spec passes but the corresponding feature test fails, the work is NOT done. Write/update the feature test first (or alongside), model tests second, request specs only for uncovered edge cases. Never declare complete on request/model specs alone when a feature test exists or is expected. Run verification in priority order (feature → model → request) and stop on first failure. See `docs/TEST_PRIORITY.md`.
- **Verification recipe (mandatory)** — Verify every change with the tiered `bin/*` recipe in `docs/TEST_PRIORITY.md` §4: conditional `bin/parallel_reset` (migration/schema drift only), then feature → model/job/service → request via separate `bin/parallel_rspec` invocations (stop on first failure), always finishing with `bin/rubocop` + `bin/brakeman`, plus the conditional `bin/check_*` gates your change touches. Record the exact commands and counts as evidence; never declare done without them.

## Model Structure
- All `app/models/*.rb` follow the canonical order in `docs/MODEL_STRUCTURE.md` (concerns → constants → attributes → enums → macros → associations → scopes → validations → callbacks → methods). Run `bin/rubocop` to verify.

## Kredis (Cache Store) Rule
- **Never** use low-level `Kredis.redis` or kredis proxy built-ins (`.value`, `.increment`, ...) in services/controllers/jobs. The owning model wraps them behind domain-named methods (e.g., `Stock#available_count`, `Company#record_credit_usage!`) so the backend can swap Kredis ↔ DB without changing callers. See `docs/KREDIS.md`.

## BE↔FE Documentation
- Headers are the source of truth for which Stimulus controller calls which BE action. Keep them accurate; delete entries when an endpoint/pair is removed. See `V1Controller`, `OrdersController`, `PagesController`, `MockQrGatewayController`, `RetailCashierController` for the template.

## Full Guidelines
`README.md` is auto-loaded into every session alongside this file (via `.opencode/plugins/skyceer-context.js`, since OpenCode V2 ignores the `instructions` field in `opencode.json`). It covers:
- Stimulus naming conventions & inheritance
- Global Helpers (fetchJson, form, openModal, toast, tooltip)
- Type definitions (JSDoc patterns)
- Form engine lifecycle
