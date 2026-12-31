# Personal Data Protection — Vietnam Law 91/2025/QH15

> **Status**: Internal engineering contract — newly adopted 2026-12-10.
> **Scope**: Every feature that collects, stores, displays, exports, searches,
> logs, deletes, or sends personal data, in the app (web, mobile, AI) or to a
> third party. Read this doc **before coding** when the task matches — see the
> trigger list in §6 and the Doc Map row in `AGENTS.md`.
> **Not legal advice**: this is an engineering summary of the brief for Law
> 91/2025/QH15. Verify any specific obligation (deadlines, thresholds, fines,
> DPIA/transfer-dossier triggers) against the official text and qualified
> counsel before filing, signing, or telling a customer the app complies.

## 1. The law in one page

**Law on Personal Data Protection No. 91/2025/QH15** (promulgated 26 June
2025, effective **1 January 2026**) replaces the Decree 13/2023/NĐ-CP regime
with a full statute. It applies to domestic and foreign organizations and
individuals processing the personal data of Vietnamese citizens, including
foreign platforms serving Vietnam.

| Requirement | What it means |
|---|---|
| **Two data classes** | *Basic* personal data (name, email, phone, activity history…) and *sensitive* personal data (financial, health, biometric, location, political views…) — sensitive data carries heavier duties. See §3. |
| **Strict consent** | Valid only if voluntary, explicit, and given **for each specific purpose** (granular). Must be verifiable/reproducible. Bundling purposes is prohibited; silence or non-response is **not** consent; pre-ticked boxes are prohibited. |
| **Data-subject rights** | Be informed; give/withdraw consent; access; rectify; request deletion/destruction; restrict or object to processing; claim damages. |
| **Controller/processor duties** | Data Protection Impact Assessment (DPIA) dossier; cross-border transfer impact dossier where applicable; appoint a Data Protection Officer (DPO) or department; notify breaches within the statutory window (brief states typically 72 hours — **verify**). |
| **Sanctions** | Buying/selling personal data is strictly prohibited (brief: fines up to 10× illicit revenue). Other organizational violations may incur fines up to VND 3 billion, or revenue-based calculations for cross-border violations (brief figures — **verify** before quoting externally). |

## 2. the two legal roles

The app is a B2B multi-tenant SaaS, so it sits in **both** roles at once —
classify every feature by which hat it wears:

| Role | When the app is in it | Example data |
|---|---|---|
| **Data Controller** | Data about the own users, collected for the own purposes | Account holders, sign-in/session data, billing contacts of subscribing companies |
| **Data Processor** | Data a subscribing business puts into the app about *its* people | Tenant's employees, customers, patients, candidates entered by the tenant |

Consequences: as Processor, the app needs a Data Processing Agreement (DPA)
with enterprise tenants and must only process tenant data on the tenant's
instructions; as Controller, the app itself owes consent, notice, rights
handling, and breach duties for its own account data. Never blur the two in
UI copy, contracts, or code paths.

## 3. Data classification (the app map)

Classify **before** building. Sensitive until proven basic:

| Class | the app examples (non-exhaustive — audit pending, §8) |
|---|---|
| **Sensitive** | Citizen ID/CCCD numbers; salary, payroll, allowances; bank accounts; health/medical and exam-health data; biometrics (face/avatar-as-identifier, fingerprints if ever added); precise location; financial records tied to a person (invoices/payments *of* an individual); political/religious views if captured anywhere |
| **Basic** | Full name, email, phone, job title, department, employee/customer code, activity/attendance history, contact details entered for operations |

**Invisible-data trap:** schema alone does not reveal classification.
Category dynamic properties (`property_string_*` …), Profile/SubProfile
buckets (`docs/PROFILE_SUBPROFILE.md`), jsonb/store-accessor payloads,
imports, and exam answers can all carry personal — even sensitive — data
without any column name saying so. Assume a free-form/dynamic field *may*
hold sensitive data and ask what the tenant puts there.

**Audit results (2026-12-10; User reduced 2026-12-17):** the machine-readable registry is
`PERSONAL_DATA_FIELDS` in `config/initializers/constants.rb` (guarded by
`spec/models/personal_data_registry_spec.rb`): `User` basic **email only** —
the 2026-12-17 refactor (plan:
`docs/superpowers/plans/2026-12-17-remove-personal-columns-from-user.md`)
dropped `username/name/first_name/last_name/avatar/phone_number/country`
from `users` and made `User#avatar` delegate to the first linked Employee
record, so the platform (Controller) stores no profile photo or contact data
for its own accounts. The system referral program (shipped 2026-12-22) adds no `User` columns either: `SystemReferral` holds the share code + pool balance and `SystemReferralAppointment` the referrer↔referred user-id linkage — **basic** data (pseudonymous code, linkage, company promo amounts), never indexed in Meilisearch and never showing the counterpart's name/email; erasure scrubs these rows (§5); `Employee` sensitive `monthly_salary_cents`,
`monthly_allowance_cents`, `bank_account`, `tax_id`; `Customer` sensitive
`tax_id`, `vat_id`. The employees API payload deliberately excludes the
employee sensitive fields (payroll reads them server-side only) — the
registry spec fails if that exposure changes. Dynamic slots follow the
tenant's per-field label (below), defaulting to `none`; metadata/jsonb
payloads remain sensitive-capable wherever a tenant puts personal data in
them, so new stores still need the §6 STOP gate.

**Dynamic-property classification (2026-12-10; default revised 2026-12-11):**
`PropertyMapping` entries carry `personal_data_class`
(`none/basic/sensitive`) + optional `purpose`, labelled in the Property
Mapping editor. **Owner decision 2026-12-11:** unlabeled entries default to
`none` on every resource, including person resources — most dynamic data is
not sensitive, default-sensitive hurt UX and search performance before
release, and the product carries notices (editor help, list/form reminders)
telling tenants to label bank/health/ID/salary fields sensitive. Residual
risk accepted by the owner: unlabelled sensitive data stays visible and
searchable until labelled; the tenant (Controller for its people data) owns
correct marking, the app (Processor) enforces the label; counsel/DPIA
confirmation is PDP-3 (§8), not yet obtained. Enforcement for
sensitive-labelled slots: columns sync into TableConfigs as hidden; values
are masked (`••••••`) in employee/customer read payloads (index/show) unless
the actor is platform staff, the company owner, or the linked user themself
(edit payloads stay unmasked for holders of the update permission so forms
round-trip); in Meilisearch documents for person models, sensitive slots are
**nulled at index time** (`DynamicSearchConcern`) so the raw value is never
copied into the index, while `none`/`basic`/unlabeled slots index, search
and filter normally (pre-PDP performance preserved — no DB search fallback).
Relabelling a mapping enqueues a reindex of its bound person records, so a
value leaves/enters the index when its label flips. **Ops:** person-model
Meilisearch indexes must be reindexed after deploy (settings regain the
slot attributes; existing documents are rebuilt with the transform).

## 4. Engineering obligations

### 4.1 Consent & onboarding UX

- Separate, unticked consent control **per purpose** (e.g. account terms,
  marketing communications are distinct) — never one bundled
  “agree to everything” checkbox, never pre-ticked.
- Users/tenants must be able to **view, export, edit, and withdraw** consent
  at any time; withdrawal must actually stop that processing.
- Record consent verifiably (who, when, which purpose, which notice version)
  so it can be reproduced on request. A checkbox with no server-side record
  is not evidence.
- When a *new* purpose appears later (new AI feature, new sharing), that is
  new processing — it needs its own consent basis, not a quiet reuse.

### 4.2 Tenant isolation, access, encryption, audit

- Prove tenants cannot leak into each other: strict `company_id` scoping on
  every query/path (see `docs/SYSTEM_COMPANY.md`, `docs/ABAC.md`), row-level
  isolation, and least-privilege RBAC — especially for §3 sensitive fields.
- Encryption in transit (TLS) everywhere; evaluate field-level encryption
  for the most sensitive values (CCCD, bank account, salary) as part of the
  §8 backlog — do not invent ad-hoc crypto in feature code.
- **Audit logging** for read/update/delete of sensitive data: who looked at
  what, when. Logs themselves become personal-data stores — never log
  sensitive values (no CCCD/bank/salary/health payloads in logs, error
  reports, analytics, or LLM prompts).
- Search only through Meilisearch per `docs/MEILISEARCH.md` — and remember
  the index is a second copy of the data (§4.4).

### 4.3 Cross-border transfers & sub-processors

Hosting or tooling outside Vietnam **is** a cross-border transfer (brief):
non-VN application/database hosting, object storage (e.g. Cloudflare R2 —
see `docs/STORAGE.md`), email providers (production: Resend, since
2026-12-31), payment gateways, and AI providers
(see `docs/AI_PROVIDERS.md`, `docs/AI_CHAT.md`).

- Any new recipient of personal data triggers the STOP gate (§6): purpose,
  data classes sent, recipient location, DPA/sub-processor terms
  (in particular: no training on customer data), and whether a transfer
  dossier/DPIA is required are settled **with the user first**.
- Minimize what leaves: send anonymized/minimized data to LLMs and
  third parties whenever the feature allows it; never send production
  personal data to an external service “just to debug”.
- Prefer in-Vietnam or nearest-region hosting/replicas when sensitive data
  is processed at scale (decision recorded in the §8 backlog, not per-PR).

### 4.4 Retention, deletion, lifecycle

- Delete/destroy data when its purpose ends: employee leaves a tenant,
  subject withdraws consent or requests erasure, tenant cancels.
- **Soft delete is not erasure.** Hard-delete paths must cover every copy:
  primary DB, Meilisearch indexes, exports/reports already generated as far
  as feasible, caches/Kredis, backups (documented expiry), and any
  third-party/sub-processor copies you control.
- Whole-tenant offboarding = tenant-scale version of the above; cancelling
  an account must not silently leave employee/customer data behind.
- Retention periods per data class are **not yet defined** (§8) — until they
  are, do not add new “keep forever” stores of personal data.

### 4.5 Subject rights & incident response

- Support access / rectification / erasure / restriction / objection /
  consent-withdrawal requests end-to-end (BE + FE + proof), per role in §2.
  A request that deletes the DB row but leaves index/export copies is not
  fulfilled (§4.4).
- Breach readiness: anomaly/intrusion alerting and a notification workflow
  inside the statutory window (brief: typically 72 hours from detection —
  **verify** the current deadline and the exact authority/subject notices).
  This doc does not create an incident response; §8 tracks building one.

### 4.6 Cookies, browser storage & web fonts

Inventory (audited 2026-12-10; `storage_view_mode` added 2026-12-14):
The app sets only strictly-necessary/
functional storage — the signed `session_token` cookie, the `is_signed_in`
cookie, the `language_code` cookie (1 year), and localStorage
(`languageCode`, dark-mode preference, client-cache workspace sync,
`storage_view_mode` — Cards/List folder-browser preference, no PII). There
are **no analytics, advertising, or marketing trackers** and no third-party
tracking scripts, so there is deliberately **no cookie-consent banner**:
consent for non-essential categories would be meaningless today. This is
*not* a permanent exemption — see the STOP rule in §6.

Web fonts are **self-hosted** since 2026-12-10: Inter, Plus Jakarta Sans
(latin/latin-ext/vietnamese subsets) and Material Symbols Outlined are
vendored as woff2 under `app/assets/fonts/` (licenses alongside) and served
same-origin via Propshaft (`app/views/layouts/_font_faces.html.erb`). Page
views no longer send visitor IPs to Google Fonts/gstatic; Google appears in
the policy only for sign-in (and Gemini for AI, §4.3).

## 5. What “later” means (not yet implemented)

Implemented 2026-12-10 (first 🟢 batch): Privacy Policy + Terms pages
(EN/VI Markdown in `config/legal/{en,vi}/*.md`, rendered by the legal page controllers), the
append-only `consent_records` table with sign-up gating (email + Google),
existing-user re-acceptance via the Privacy Center (My Profile → Privacy &
Data, marketing grant/withdraw), footer links, just-in-time notices
(export/import/AI chat/payroll), the classification registry above, and
self-hosted web fonts (no Google Fonts requests; §4.6). Dynamic-property
labelling followed 2026-12-10/11 with the §3 default revised to `none` and
per-record Meilisearch nulling for sensitive slots (Option B).
Policy facts confirmed by the owner 2026-12-10: no postal address
published (skyceer.com), privacy contact pkphung2001@gmail.com,
DigitalOcean hosting in Singapore, Cloudflare R2 storage, Google Gemini
AI, Google sign-in, no analytics/marketing trackers, laws of Vietnam
govern, and the 90-day purge/backup-overwrite retention schedule.
Tenant DPA shipped 2026-12-12 as **Annex A inside the Terms of Service**
(EN/VI Markdown, same `terms_of_service` consent): processor terms for
Company Data (instructions, confidentiality, security, sub-processors,
rights assistance, breach notification to the company, 90-day
purge/return). DPIA and cross-border transfer dossiers remain PDP-3.
**Ops caveat:** the 90-day backup overwrite and the purge job must
actually be configured/built (Phase 2, §8) for the published wording to
be true; until then the schedule is a commitment, not a mechanism.

Account erasure for **normal users** shipped 2026-12-11 (plan:
`docs/superpowers/plans/2026-12-11-user-account-erasure.md`): a dedicated
Privacy Center delete page + `Users::AccountErasureService` erase only the
User credential layer, unlink Employee/Customer person records (which stay
the company's responsibility, discard-only today), and keep consent rows +
an erasure receipt as opaque-ID tombstones (FK dropped, no name/email).
Support-ticket comments are Employee-authored only in the same change —
platform staff reply as a `system_employee` in the system company. Owners
and system/staff accounts are excluded from account deletion.

**Delayed purge (shipped 2026-12-11, plan
`docs/superpowers/plans/2026-12-11-purge-user.md`):** confirming deletion no
longer erases instantly. It creates a `PurgeUser` row (`purge_users`):
`grace_period_days` snapshotted from `ACCOUNT_DELETION_GRACE_DAYS` (30) and
`purge_at` derived from that column — changing the constant later affects
only new schedules, never deadlines already emailed to users. Scheduling
destroys every session and locks sign-in (web, Google, mobile) for the whole
window; nothing irreversible happens (person links, MFA, appointments
intact), so the emailed restore link (signed token bound to the row,
restore-only page, no auth) cancels the purge. A daily
`PurgeUsers::DueSweeperJob` claims due rows (guarded status flip, stale
reset, one reminder 7 days before `purge_at`) and enqueues per-record
`PurgeUserJob`s; the worker re-checks eligibility, runs the original erase
steps, and completes the row in the same transaction. Failures back off
(`attempts`/`next_attempt_at`) and dead-letter for manual handling — never
silently restored or purged. The email stays reserved during the window
(same-email re-registration blocked by the unique index). Platform staff
manage the queue at `/admin/purge_users` (sidebar "User Purges"): monitor
by status and cancel / purge-now / retry rows, with each admin action
stamped into the row's `metadata["admin_actions"]` (staff ID + timestamp).

**Extension recipe — adding the next `PurgeX` (e.g. `PurgeCompany` for
PDP-4 tenant offboarding):**

1. New table `purge_<resources>` + model `Purge<Resource>` with this same
   contract: opaque subject id (no FK, row survives the destroy as audit),
   `grace_period_days` snapshot (resource retention source may be a constant
   or a per-company policy — decide per resource), derived `purge_at`,
   `status` (pending/processing/completed/cancelled/dead_letter),
   `attempts`/`next_attempt_at`/`locked_at`/`last_error`, partial unique
   index for one active purge per subject, standard system-fields block.
2. Schedule phase in the resource's service (one transaction): eligibility
   check → create row → immediate tombstone effects for that resource
   (revoke sessions/tokens, block every sign-in/access entry point, remove
   from search/cache) — report these in the model header.
3. Restore path only if the resource has an undo window: signed token bound
   to the row + restore-only confirm page, deadline enforced server-side
   from `purge_at`, never by mail timing.
4. `Purge<Resource>s::DueSweeperJob` in `config/recurring.yml`: stale reset,
   guarded claim in batches (partial index on due rows), per-record enqueue.
5. Per-record worker: idempotent step checklist in dependency order (DB rows
   → Meilisearch documents → storage objects → `versions` → cache/Kredis),
   per-system receipts on the `DataSubjectRequest`/domain receipt, backoff
   then dead-letter. "Already gone" is success, not failure.
6. Specs feature → model → request (including sign-in/access refusal while
   scheduled and direct-API bypass attempts), then this doc + `docs/TODO.md`
   PDP-4 + chatbot page docs (user-visible changes only) in the same change.

Still **not** implemented: company/tenant hard-delete across
DB/index/storage/backups and retention/anonymization for company records
(soft-delete only — `docs/TODO.md` #84), no consent-record subsystem beyond
account policies and marketing, no field-level encryption, no
DPIA/transfer dossier, no DPO appointment, no breach workflow, no
subject-rights export flows (intake/SLA clocks beyond the account-erasure
receipt).
§8 is the backlog; the items above exist so new work stops making the gap
bigger.

## 6. Agent rule — STOP gate (mandatory)

The short version lives in `AGENTS.md`; this section is the contract.

**Trigger — read this doc before coding if the task:**

- adds/changes a field, dynamic property, profile bucket, import, or seed
  that could hold personal data (§3), *including* realistic fake people
- displays, exports (CSV/PDF/print), searches/indexes, logs, or analyzes
  personal data — or changes who (role/company) can see it
- adds consent/terms/privacy/marketing UI, or any onboarding step
- deletes/anonymizes data, handles employee departure or tenant cancellation
- sends data to any external system: AI/LLM provider, email/SMS, payment,
  analytics, webhook, storage/CDN outside the current hosting region
- adds any third-party script, analytics/marketing tracker, or new browser
  storage (cookies/localStorage): cookie consent must be designed **before**
  the script loads — load-blocking until granted, a `cookies` purpose in
  `consent_records`, and Privacy Center category toggles (§4.6). Never ship
  a tracker first and a banner later

**Before coding, answer in the plan/PR description:** data class (§3) ·
role (§2) · consent/legal basis · audience & least-privilege check (§4.2) ·
recipients & locations (§4.3) · retention/deletion path incl. index copies
(§4.4) · rights impact (§4.5).

**STOP and ask the user** (do not guess, do not proceed) when any of these
is unresolved: sensitive data involved; a new external/AI sub-processor or
cross-border recipient; consent UX or bundling questions; erasure/hard-delete
or retention behaviour; subject-rights handling. The user is in Vietnam and
explicitly does not want legal trouble “in any case” — when in doubt, stop.

**Never, in any feature:**

- real personal data in seeds, specs, fixtures, screenshots, or logs —
  use clearly fake data (`docs/TEST_PRIORITY.md` specs included)
- pre-ticked, bundled, or silence-as-consent UI; consent with no record
- identifiable PII to an LLM/third party outside §4.3 conditions (minimize/
  anonymize, no training use), or production data sent out for debugging
- soft-delete-only “deletion” where §4.4 requires erasure
- new “keep forever” copies of personal data (exports, indexes, caches,
  analytics events) without a deletion path

## 7. Worked triggers (examples)

| Change | Stop-gate check |
|---|---|
| New employee field “bank account” | Sensitive (§3): who sees it (RBAC), encryption backlog item, never in logs/exports by default, hard-delete on departure |
| CSV export of customers | Basic→sensitive depending on columns: export is a copy — who may export, audit it, deletion path for generated files |
| New AI summarizer over tickets | Sub-processor/cross-border (§4.3): minimize/anonymize PII in prompts, no-training terms, user approval before wiring |
| Tenant cancels subscription | §4.4 offboarding: DB + Meilisearch + storage + backups expiry, not just `company.active = false` |
| Marketing opt-in checkbox on sign-up | §4.1: separate unticked control, server-side consent record, withdrawable |

## 8. Later backlog (handle after this doc — do not start silently)

Priority order for follow-up work items (each needs its own plan/spec).
Status is tracked in the **PDP feature backlog in `docs/TODO.md`**
(PDP-1…PDP-8); this list is the contract-side summary:

1. **Classify** every remaining personal-data surface (profile buckets,
   indexes, exports, log sinks, suppliers/tickets) and generate the
   inventory from the registry — dynamic-property labelling shipped
   2026-12-10 (§3); extend the §3 registry from the 2026-12-10 base audit.
2. **Legal paperwork** (with counsel/DPO): Privacy Policy split by
   Controller/Processor role, standard tenant DPA (shipped 2026-12-12 as
   Annex A inside the Terms of Service), DPIA dossier,
   cross-border transfer dossier(s) for current hosting/sub-processors.
3. **Consent subsystem (remainder)**: account policy acceptance and
   marketing grant/withdraw shipped 2026-12-10; remaining purposes
   (analytics, AI processing) and tenant-level DPA acceptance still to add.
4. **Retention & hard delete** across DB/index/storage/backups (§4.4);
   supersedes `docs/TODO.md` #84. Account-level scheduled purge for normal
   users shipped 2026-12-11 (§5, `PurgeUser` + 30-day undo); tenant/company
   purge (`PurgeCompany`) and backup expiry remain.
5. **Field-level encryption + audit logging** for sensitive classes (§4.2).
6. **Subject-rights workflows** (§4.5) and **breach notification procedure**
   (verify deadline, authorities, templates; drill it).
7. **Sub-processor register**: every external recipient, location, data
   classes, DPA/no-training status (§4.3) — keep current as §6 triggers fire.

## 9. Related contracts

`docs/ABAC.md` (permissions) · `docs/SYSTEM_COMPANY.md` (tenancy) ·
`docs/AUTHENTICATION.md` (sessions) · `docs/MEILISEARCH.md` (index copies) ·
`docs/AI_PROVIDERS.md` / `docs/AI_CHAT.md` (AI sub-processors) ·
`docs/STORAGE.md` (hosting/transfer) · `docs/IMPORT.md` / `docs/EXPORT.md`
(data in/out) · `docs/HR.md` (employee data) ·
`docs/PROFILE_SUBPROFILE.md` (dynamic personal data) · `docs/TODO.md` #84.
