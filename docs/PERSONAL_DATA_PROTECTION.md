# Personal Data Protection — Vietnam Law 91/2025/QH15

> **Status**: Internal engineering contract — newly adopted 2026-12-10.
> **Scope**: Every feature that collects, stores, displays, exports, searches,
> logs, deletes, or sends personal data, in Skyceer (web, mobile, AI) or to a
> third party. Read this doc **before coding** when the task matches — see the
> trigger list in §6 and the Doc Map row in `AGENTS.md`.
> **Not legal advice**: this is an engineering summary of the brief for Law
> 91/2025/QH15. Verify any specific obligation (deadlines, thresholds, fines,
> DPIA/transfer-dossier triggers) against the official text and qualified
> counsel before filing, signing, or telling a customer Skyceer complies.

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

## 2. Skyceer's two legal roles

Skyceer is a B2B multi-tenant SaaS, so it sits in **both** roles at once —
classify every feature by which hat it wears:

| Role | When Skyceer is in it | Example data |
|---|---|---|
| **Data Controller** | Data about Skyceer's own users, collected for Skyceer's own purposes | Account holders, sign-in/session data, billing contacts of subscribing companies |
| **Data Processor** | Data a subscribing business puts into Skyceer about *its* people | Tenant's employees, customers, patients, candidates entered by the tenant |

Consequences: as Processor, Skyceer needs a Data Processing Agreement (DPA)
with enterprise tenants and must only process tenant data on the tenant's
instructions; as Controller, Skyceer itself owes consent, notice, rights
handling, and breach duties for its own account data. Never blur the two in
UI copy, contracts, or code paths.

## 3. Data classification (Skyceer map)

Classify **before** building. Sensitive until proven basic:

| Class | Skyceer examples (non-exhaustive — audit pending, §8) |
|---|---|
| **Sensitive** | Citizen ID/CCCD numbers; salary, payroll, allowances; bank accounts; health/medical and exam-health data; biometrics (face/avatar-as-identifier, fingerprints if ever added); precise location; financial records tied to a person (invoices/payments *of* an individual); political/religious views if captured anywhere |
| **Basic** | Full name, email, phone, job title, department, employee/customer code, activity/attendance history, contact details entered for operations |

**Invisible-data trap:** schema alone does not reveal classification.
Category dynamic properties (`property_string_*` …), Profile/SubProfile
buckets (`docs/PROFILE_SUBPROFILE.md`), jsonb/store-accessor payloads,
imports, and exam answers can all carry personal — even sensitive — data
without any column name saying so. Assume a free-form/dynamic field *may*
hold sensitive data and ask what the tenant puts there.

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
see `docs/STORAGE.md`), email providers, payment gateways, and AI providers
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
  This doc does not create an incident process; §8 tracks building one.

## 5. What “later” means (not yet implemented)

Nothing in §4 is claimed done. Known gaps today: soft-delete only (no
retention/anonymization — `docs/TODO.md` #84), no classification audit of
columns/dynamic fields, no consent-record subsystem, no field-level
encryption, no hard-delete across DB/index/backups, no tenant DPA or DPIA/
transfer dossier, no DPO appointment, no breach workflow. §8 is the backlog;
this doc exists now so new work stops making the gap bigger.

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

Priority order for follow-up work items (each needs its own plan/spec):

1. **Classify** every personal-data column, dynamic-property use, profile
   bucket, index, export, and log sink (§3 audit) — output: the inventory
   this doc's examples currently approximate.
2. **Legal paperwork** (with counsel/DPO): Privacy Policy split by
   Controller/Processor role, standard tenant DPA, DPIA dossier,
   cross-border transfer dossier(s) for current hosting/sub-processors.
3. **Consent subsystem**: granular purposes, verifiable records, view/
   export/withdraw UI (§4.1).
4. **Retention & hard delete** across DB/index/storage/backups (§4.4);
   supersedes `docs/TODO.md` #84.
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
