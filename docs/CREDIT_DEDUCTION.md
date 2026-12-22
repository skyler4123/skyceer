# Credit Deduction System

> **Status**: Live. Two usage types: **Resource Usage** (flat price per record
> creation, accumulated in `credit_cache`, settled into the wallet every
> 5 minutes) and **Storage Usage** (daily scan, live deduction, full audit).
> Page access is free — viewing a dashboard never deducts.
>
> **Hard boundary**: wallet money OUT happens on exactly two paths, both
> allowlisted in `spec/services/credit_deduction_boundary_spec.rb`:
> `CounterUsageJob` → `Storage::CounterService` → `StorageUsageService`
> (storage rent), and `CompanyResourceUsageSettlementJob` →
> `ResourceSettlementService` → `BaseService.deduct_amount`. No other job,
> service, import, or seed may call `CompanyCreditDeduction::*` deduction
> entry points, `CompanyWallet#deduct_from!`, or `Company#record_credit_usage!`.
> Imports may only bulk-charge pending via `ResourceUsageService.charge_bulk`.
> Record *creation* is not deduction: the `ResourceUsageChargeable`
> `after_commit` callback increments a Redis pending counter on any creation
> path (controllers, jobs, seeds, imports) — including for suspended
> companies, deliberately (friendly policy, §1).

---

## 1. Overview

Credit consumption has two kinds, with different economics:

| | Resource Usage | Storage Usage |
|---|---|---|
| **Charged when** | a priced record is created (branch/employee/customer/product/stock/service/facility/event) | daily scan counts bytes above the free tier |
| **Price** | flat per type in `RESOURCE_USAGE_RATES` (constants.rb) | `STORAGE_CREDITS_PER_GB_PER_DAY` prorated per scan |
| **Hot path** | one Redis `INCRBY` in `credit_cache` via `after_commit` — no DB, no lock, no balance check | none (daily batch by construction) |
| **Wallet deduction** | settlement job every 5 minutes, aggregated per company | live at scan time |
| **Audit** | aggregated `CompanyWalletLog` rows with per-type breakdown metadata + daily/monthly totals | one `CompanyStorageUsageLog` per scan slot (full snapshot) |
| **Usage page** | pending counters make today's total correct instantly | storage card history |

> **Storage hard cap (not a deduction):** new `StoredFile` uploads are rejected when they would push a company over `STORAGE_QUOTA_LIMIT_BYTES` (1 GB = 1024 MB per company; `StoredFile#within_storage_quota`, no-op when `STORAGE_QUOTA_ENABLED` is false — see `docs/STORAGE.md` §7). The cap blocks creation only and never moves wallet money, so the two-path deduction boundary below is unchanged; charging above the 250 MB free tier and up to the cap is exactly the daily scan described here.

### The Friendly Policy (locked)

- **Never check balance before creating.** Creation always succeeds, even for
  suspended companies; suspension (≤0 total) only blocks at the FE/controller
  gate (§5.2) once the wallet reflects it — i.e. at the next settlement.
- **Never double-charge > never free.** A lost pending charge (Redis outage,
  crash mid-claim) is accepted; a duplicate wallet deduction is a product-killing
  bug. The settlement claim protocol (§2) is built around this priority.
- **Seeds/demo charge too**, for consistency (signup promo absorbs seeding).
- **Suspended companies keep accruing.** Any creation path (jobs, imports,
  async pipelines) charges pending while suspended; settlement pushes `main`
  further negative. How a suspended company creates records is explicitly not
  policed.
- **Every number is a constant** in `config/initializers/constants.rb`:
  `RESOURCE_USAGE_RATES`, `RESOURCE_USAGE_SETTLEMENT_INTERVAL_SECONDS`,
  `RESOURCE_USAGE_SETTLEMENT_BATCH_SIZE`, `RESOURCE_USAGE_SETTLEMENT_LOCK_TTL_SECONDS`.

### Deduction Boundary — Two Paths Only

| Path | May deduct (wallet OUT)? | May charge pending? | May grant (IN)? |
|------|--------------------------|---------------------|-----------------|
| `CompanyResourceUsageSettlementJob` → `ResourceSettlementService` | ✅ allowlisted | — | ❌ |
| `CounterUsageJob` → `Storage::CounterService` → `StorageUsageService` | ✅ allowlisted | — | ❌ |
| Model `after_commit` on priced creates (any path) | ❌ | ✅ (1 INCRBY) | ❌ |
| Imports run (bulk, once per run) | ❌ | ✅ via `charge_bulk` only | ❌ |
| `CompanyUsageSyncJob` (drains storage counter) | ❌ | ❌ | ❌ |
| Promo campaign job / top-up completion | ❌ | ❌ | ✅ |
| System referral allocation (`SystemReferrals::AllocateService`) | ❌ | ❌ | ✅ (promo, `source:` the allocation ledger row) |
| Order finalization job | ❌ (its creates charge pending via callback) | via callback | ❌ |
| Seed services (direct calls) | ❌ | via callback only | ✅ (demo top-ups) |

The mechanical guard is `spec/services/credit_deduction_boundary_spec.rb`,
which scans `app/jobs`, `app/services/**`, `app/services/imports`, and
`app/services/seed` for deduction entry points and allowlists exactly the two
chains above plus the imports bulk-charge.

---

## 2. The Resource Usage Charge + Settlement Paths

### 2.1 Charge (hot path — one Redis op)

**Files**: `app/models/concerns/resource_usage_chargeable.rb`, `app/services/company_credit_deduction/resource_usage_service.rb`, pending wrappers on `app/models/company_wallet.rb`.

Priced models include the concern; it registers `after_commit :charge_resource_usage, on: :create` (**after_commit**, never `after_create` — a rolled-back transaction must not phantom-charge). The callback delegates to `ResourceUsageService.charge(company:, resource_type:, source:)`, which looks up `RESOURCE_USAGE_RATES[resource_type]` (miss = free no-op) and calls `CompanyWallet#charge_resource_usage!`: one Kredis `INCRBY` on `companies:<id>:resource_pending:<type>` plus `SADD` in the global `credit:pending_companies` set. No DB reads/writes beyond the record's own creation, no wallet lock, no `workflow_status` check. Any failure is rescued and logged (`[ResourceUsage] charge failed …`) — creation already committed and must never break; the charge is simply lost (friendly policy). There is deliberately **no live-DB fallback**: an ambiguous Redis timeout may have applied the INCR, so a fallback deduction could double-charge.

Bulk paths suppress per-row callbacks with `ResourceUsageService.without_charging { }` (thread-local) and charge once via `.charge_bulk(company:, resource_type:, count:)` — imports do exactly this at run end, so part-failed rows never charge.

### 2.2 Settlement (every 5 minutes)

**Files**: `app/jobs/company_resource_usage_settlement_job.rb` (recurring.yml `every 5 minutes`, mirroring `RESOURCE_USAGE_SETTLEMENT_INTERVAL_SECONDS`), `app/services/company_credit_deduction/resource_settlement_service.rb`.

1. The job takes the single-runner lock (`CompanyWallet.with_resource_settlement_lock`, a `SET NX` token in `Rails.credit_cache` with `RESOURCE_USAGE_SETTLEMENT_LOCK_TTL_SECONDS` TTL). A second overlapping run skips entirely.
2. It iterates `CompanyWallet.pending_resource_company_ids` (the pending set — never a key scan, never `Company.for_background_jobs`; suspended companies MUST settle, and disabled companies with leftover pending settle too).
3. Per company, `ResourceSettlementService` **claims decrement-first**: per type, read the counter then immediately `DECRBY` the read amount. Charges landing after the read stay pending for the next run. A hard crash between claim and deduction loses at most that window's charges (free) — never duplicates.
4. One aggregated `BaseService.deduct_amount` (plan → promo → main, main may go negative) writes one `CompanyWalletLog` per bucket touched, description `Resource usage settlement — Employee ×12 (1,200 credits), …`, metadata `{ breakdown: { employee: { credits:, count: } }, total_credits: }`.
5. On deduction failure every claimed amount is **released** back to pending (`release_resource_usage!`) and retried next run. On success the total is added to `CompanyDailyUsage` (drain hour) / `CompanyMonthlyUsage` (drain day) directly — the `credit_usage` counter is not used on this path — and pending-set membership is refreshed remove-then-recheck-readd (closes the concurrent-charge race).

The dashboard JSON payload is cached for 5 minutes (`DASHBOARD_CACHE_EXPIRY`, `docs/CACHE.md` §7); page access is free, so caching never interacts with billing.

---

## 3. The CompanyCreditDeduction Service Layer

```
app/services/company_credit_deduction/
├── base_service.rb                  # The epic — deduction core (priority + metering)
├── storage_usage_service.rb         # Storage Usage: explicit per-scan cost, live path
├── resource_usage_service.rb        # Resource Usage hot path: pending INCRBY in credit_cache
└── resource_settlement_service.rb   # Settlement: claim → deduct_amount → daily/monthly
```

### 3.1 `CompanyCreditDeduction::BaseService` — The Epic

One purpose: **move credits out of the company wallet with the bucket priority, and (live path only) meter the usage.**

Two entry points share one core (`deduct_from_wallet`):

| Entry | Caller | Meters `credit_usage`? |
|-------|--------|------------------------|
| `#call` (subclass contract below) | `StorageUsageService` only | ✅ always |
| `.deduct_amount(company:, amount:, description:, action_type:, source:, metadata:)` | `ResourceSettlementService` | ❌ (settlement writes daily/monthly itself) |

Live-path subclass contract:

```ruby
class CompanyCreditDeduction::StorageUsageService < CompanyCreditDeduction::BaseService
  def action_type = "storage_usage"   # explicit computed cost, not a rates key
  def cost = @storage_cost
end
```

| Method | Default | Override? | Purpose |
|--------|---------|-----------|---------|
| `action_type` | **required** (raises if missing) | Always | Key into `RESOURCE_USAGE_RATES`; mirrored in `CompanyUsageLog.action_type` |
| `cost` | `RESOURCE_USAGE_RATES[action_type]` | Optional | Explicit pricing (storage overrides with its computed per-scan cost) |
| `description` | `action_type` humanized | Optional | Audit trail text |
| `should_run?` | `company.present?` | Optional | Place-specific guards |

### 3.2 The Deduction Core (never reimplement per caller)

```
call(company:)                                  deduct_amount(company:, amount:, …)
  ├── should_run? / cost zero ──► return          (settlement guards its own zero)
  ├── wallet.with_lock
  │     ├── re-read the active CompanySubscription (inside the lock)
  │     ├── deduct plan balance first (only when the plan is active + unexpired)
  │     ├── deduct promo balance next (clamped under the lock)
  │     └── deduct main balance last (absorbs the remainder, even below zero)
  ├── if balance_before < 0: warn + sync_credit_status!
  └── record_credit_usage!(cost)                  ← live path only
```

Bucket deductions pass `metadata:` through to `CompanyWalletLog` (settlement breakdown).

**Never raises for an insufficient balance.** Negative balances are allowed:
`0 - 2 = -2` is silent. If a later deduction starts while the balance is already
negative, the service logs a warning and rechecks `workflow_status` (which derives
`suspend` for any total ≤ 0). There is no debt column and no debt absorption.

**Plan credits are skipped when the active plan has expired**, even if the
Auto Balance job has not closed it yet. This closes the window where expired
credits could still be spent. The same guard resyncs the company status from
`main + promo`, so a stale plan balance cannot mask a suspension.

**Atomic clamp:** plan and promo use `CompanyWallet#deduct_up_to!`, which
re-reads the available amount inside `with_lock` and returns only what was
taken. Two concurrent deductions can no longer drive those buckets negative.
Main keeps `deduct_from!` so it can absorb the remainder.

---

## 4. The Three-Balance Wallet

**File**: `app/models/company_wallet.rb`

The wallet stores credit balance **numbers only** (atomic-purpose pattern — no business logic). The `CompanyCreditDeduction::*` services own the priority rules; the `CompanySubscriptions::*` services own the plan lifecycle.

### Balances

| Column | Purpose | Top-up target? | Deduct order |
|--------|---------|----------------|--------------|
| `subscription_credit_balance` | Expiring plan credits (the app subscription) | ❌ No | **1st** (only while the plan is active) |
| `promo_credit_balance` | Promotional credits (signup bonus, campaigns) | ❌ No | 2nd |
| `main_credit_balance` | Purchased credits (top-ups land here) | ✅ Yes (`add_credits!`) | 3rd |

- New companies get `SIGNUP_PROMO_CREDITS` (1,000,000) in the **promo** balance at
  creation, so they start active. System-owned companies receive the same grant;
  only their suspension exemption is special.
- `main_credit_balance` is BIGINT and may be **negative**. The plan and promo
  buckets are clamped non-negative by `deduct_up_to!`. A negative total is allowed
  and derives `workflow_status: suspend`.
- `CompanySubscription` is the plan term/audit record; the wallet stores the
  active plan's remaining credits, not the grant history. Scheduled plans do not
  enter the wallet until Auto Balance activates them.

### Company Subscription Plans (the app → company)

- Plan catalog: `COMPANY_SUBSCRIPTION_PLANS` in `config/initializers/constants.rb`.
  Monthly is enabled for US/VN; quarterly/semiannual are schema-ready, disabled
  placeholders. `COMPANY_SUBSCRIPTION_BONUS_BASIS_POINTS = 2_000` means +20%
  credits on the matching top-up tier (US $5 → 600,000; VN 100,000 VND → 480,000).
  This is a credit bonus, not a price discount.
- Purchase: `CompanySubscriptions::PurchaseService` creates the same chain as a
  top-up (`CompanyOrder.kind = :subscription` → `CompanyInvoice` →
  `CompanyTransaction`) plus a pending `CompanySubscription`. The subscription
  stays **pending** until the invoice is paid.
- Payment: `CompanyOrder#complete!` routes to
  `CompanySubscriptions::PaymentService`, which activates the plan immediately
  when the queue is empty or schedules it after the live queue tail. A scheduled
  plan receives no wallet credits until Auto Balance activates it.
- Queue: one `active` plan per company (partial unique index), any number of
  paid `scheduled` plans. Only paid plans enter the queue; `pending` plans are
  ignored. New plans append after the latest `expiration_date`.
- Auto Balance: `CompanySubscriptions::AutoBalanceJob` runs every 5 minutes and
  delegates to `AutoBalanceService`. It marks the expired active plan `expired`,
  stores `credits_expired`, forfeits the remaining plan bucket, and either
  replaces the bucket with the earliest due paid scheduled plan's full grant or
  leaves it at 0. One transition per run; a backlog catches up over runs.
- `auto_renew` is stored intent (PurchaseService creates plans with it on).
  The company owner can turn it off in System → Billing
  (`CompanySubscriptions::CancelAutoRenewalService` via
  `Companies::BillingController#cancel_auto_renewal`); the current plan, its
  credits and already-paid scheduled plans are unaffected. The renewal
  charge/grant engine is not implemented yet. There is no self-serve purchase
  UI/route in this release; the plan balance appears on Billing, Usage,
  Dashboard, and Admin credits.

### Low-Level API (the only wallet mutation entry points)

```ruby
wallet.add_credits!(amount:, source:, description:)                    # top-up → main only
wallet.add_to!(balance: :promo, amount:, source:, description:)        # grant promo credits
wallet.add_to!(balance: :subscription, amount:, source:, description:) # activate/grant plan credits
wallet.deduct_up_to!(balance: :subscription, amount:, source:, ...)    # clamped plan deduction
wallet.deduct_up_to!(balance: :promo, amount:, source:, ...)           # clamped promo deduction
wallet.deduct_from!(balance: :main, amount:, source:, description:)   # main absorbs the remainder
wallet.expire_subscription_credits!(source:)                          # Auto Balance only
wallet.auto_balance_subscription!(next_amount:, expired_source:, activated_source:) # Auto Balance/Payment
```

- Every mutation runs inside **`with_lock`** (transaction + row-level `FOR UPDATE`) — concurrent deductions serialize on the wallet row.
- `deduct_from!` does **not** raise on a low balance; it subtracts the full amount and may make the main balance negative. It raises for a subscription overdraw. `add_to!` / `add_credits!` are allowed from jobs (money IN); wallet deductions (money OUT) are allowed only via `CompanyCreditDeduction::*` on the two paths in §1 — storage live, resource settlement. The deduct methods accept `metadata:` for the settlement breakdown on the wallet-log row.
- `expire_subscription_credits!` and `auto_balance_subscription!` are lifecycle write-offs, not usage; only `CompanySubscriptions::AutoBalanceService` (and the activation path in `PaymentService`) may call them. They never call `record_credit_usage!`.
- Resource Usage pending state lives on the wallet as Kredis wrappers (`charge_resource_usage!`, `pending_resource_total`, `pending_resource_breakdown`, `claim_resource_usage!`, `release_resource_usage!`, `refresh_resource_pending_membership`) plus class-level pending-set/lock helpers — never raw kredis in services (docs/KREDIS.md).
- Every mutation writes a `CompanyWalletLog` audit row with `balance_type` (`main` / `promo` / `subscription`) + before/after snapshots, then calls `company.sync_credit_status!` so the company status follows the new total.
- Balance keys are validated against `CompanyWallet::BALANCES` (single-file constant) — unknown keys raise `ArgumentError`.

### Company Credit Status (derived)

`companies.workflow_status` is derived from the usable balance:

| Value | Meaning | Web/API/mobile | Background jobs | Set when |
|-------|---------|----------------|-----------------|----------|
| `active` | Normal company with usable credit | Allowed | Processed | `total > 0` |
| `disabled` | Owner no longer uses the app | Not suspension-blocked (manual state) | Skipped | Manual/back-office |
| `suspend` | No usable credit (`total <= 0`) | Web redirects to top-up; JSON/mobile return 403 | Processed; creations still charge pending | `total <= 0` |

- `companies.lifecycle_status` is legacy and is not used for access control.
- `Company#suspended?` is backed by a `ram_cache` boolean; status changes write the
  new value locally and broadcast a `sync_cache` invalidation so every worker
  rebuilds it (see `docs/CACHE.md` §7).
- System companies are exempt from credit suspension.
- Any credit movement can move a `disabled` company back to `active` (the user
  must be able to recover by topping up).

---

## 5. Warning & Balance Display (Separate Concern)

The deduction service **only cares about deducting**. It returns no warning message. Insufficient-balance feedback is a separate concern, handled by whichever logic owns the display — e.g. the dashboard JSON already exposes the full wallet state:

```json
{
  "wallet": {
    "main_credit_balance": 98,
    "promo_credit_balance": 0,
    "subscription_credit_balance": 600000,
    "subscription_expires_at": "2027-01-08T10:00:00Z",
    "subscription_plan_code": "monthly",
    "currency": "USD"
  }
}
```

The frontend decides what to surface from those numbers. Suspension itself is
enforced by the request block (§5.2), not by a warning key. The old
`credit_warning` JSON key was removed with the demo pattern.

### 5.1 Resource Logs (Usage Page) — Always On

The **Resource Logs** card lists settled Resource Usage rows (`CompanyUsageLog`): **one row per settlement run**, written by `ResourceSettlementService` (action_type = `resource_usage`, change = −batch total credits, `balance_after` = settled wallet total — truthful because the aggregated deduction is a single wallet movement — description `Resource usage settlement`). The per-type breakdown lives in the row's `metadata` (`{ breakdown: { <type>: { credits:, count: } }, total_credits: }`, the same shape as the wallet-log metadata) and the Usage page renders it behind a **Details** expander on the row; legacy per-type rows written before the one-row-per-scan change keep their empty metadata and render without an expander. There is **no toggle** — settlement is the batching point, so detail is written there instead of on the creation hot path. The Usage payload returns the newest `RESOURCE_LOGS_LIMIT` (50) rows as `resource_logs`; the card is always visible (empty state until the first settlement).

**Pending Resource Usage is always visible.** The Usage payload's wallet snapshot carries `pending_resource_credits`, the per-type `pending_resource_breakdown`, and `effective_total_credit_balance` (settled DB total − pending). `today_total` / `monthly_total` / the today chart slot include pending, so a record created a second ago already shows. Bucket balances stay the settled DB values until settlement allocates plan → promo → main — cards therefore move in settlement steps (a round promo balance dropping by the settled batch in Image-2 fashion is expected, not a bug).

**Storage Logs are separate and always-on.** Below the Resource Logs card, the page renders the newest `STORAGE_HISTORY_LIMIT` `CompanyStorageUsageLog` rows (date, storage used, over-free-tier bytes, credits charged, skip reason). Suspended companies still see their storage history (the Usage page stays reachable while suspended).

---

## 5.2 Suspended Company — Request Blocking

A suspended company cannot use the business surface:

| Request | Result |
|---------|--------|
| Web HTML (company pages) | `302` → `new_company_top_up_path` |
| Web JSON (company pages) | `403` + `{ errors: ["Your company is suspended. Please top up to continue."] }` |
| Mobile company pages | `403` with a mobile-layout notice (top-up is web-only) |
| Top-Up / Billing / Usage | Allowed — recovery and inspection pages |
| Sign-in / root / client cache / webhooks | Allowed |

Implementation:
- `Companies::SuspendedCompanyConcern` is included **after**
  `Companies::Authorizable` in `Companies::ApplicationController`.
- `Mobile::Companies::SuspendedCompanyConcern` does the same for mobile company
  pages.
- `Companies::TopUpsController`, `Companies::BillingController`, and
  `Companies::UsageController` skip the filter.
- `Companies::TopUpsPolicy#new?` is `true` for any employee so a redirected
  employee never loops on authorization; payment initiation stays
  permission-gated.

### Shortfall guard (safety net)

The controller block is the primary prevention. The deduction service also has a
last-line guard: if a deduction reaches it while the pre-deduction balance is
negative, it logs `[CompanyCreditDeduction] deduction while negative ...` and
rechecks `workflow_status`. The first overdraw (`0 → -2`) is silent; a later
deduction while already negative logs.

---

## 6. Pricing a New Resource Type (Step by Step)

**1. Add the price** — one constant entry. The pending counter is generated from the rates keys at model load, so the price alone activates charging:

```ruby
# config/initializers/constants.rb
RESOURCE_USAGE_RATES = {
  branch: 1_000,
  employee: 100,
  customer: 50,
  product: 50,
  stock: 50,
  order: 25            # new priced type
}.freeze
```

**2. Include the concern in the model** — one line. Resource type = underscored model name (`Order` → `:order`):

```ruby
class Order < ApplicationRecord
  include ResourceUsageChargeable   # after_commit charge on create
end
```

**3. Update the callback registry** — add the model's `after_commit` row to `docs/MODEL_CALLBACKS.md` (mandatory when callbacks change).

Creation paths need no wiring: controllers, services, jobs, imports, and seeds all charge through the same callback (imports suppress per-row and bulk-charge at run end — already handled generically in `Imports::RunService`). **Never** add a balance/status guard to the callback: suspended companies deliberately keep accruing (§1).

**4. Specs** (TDD — write first): callback spec (`spec/models/resource_usage_chargeable_spec.rb` pattern — create charges, update/rollback don't), plus the feature proof (create via UI → Usage page pending → settlement).

To add a *computed-cost* deduction instead (like storage), that is a boundary change: new service under `CompanyCreditDeduction::`, allowlisted in the boundary spec, documented here first — never ad-hoc wallet writes.

---

## 7. Testing — Wallet Seeding Requirement

New companies start with `SIGNUP_PROMO_CREDITS` (1,000,000) in the promo balance.
Credit-focused tests should use the `:without_signup_promo` company factory trait
or the `seed_random_wallet!` helper so exact balance assertions stay
deterministic. The trait is not a shortcut for the state machine: it gives a
known zero baseline, and the wallet/service specs must still exercise every
transition.

### Required state transitions

| State transition | Expected status | Covered by |
|---|---|---|
| Signup init (promo 1,000,000) | `active` | `company_credit_status_spec` |
| `0` | `suspend` | `company_credit_status_spec`, `company_wallet_spec` |
| `0` → positive (`SIGNUP_PROMO_CREDITS`) | `active` | `company_credit_status_spec` |
| positive → `0` (deduction reaches zero) | `suspend` | `company_credit_status_spec`, `company_wallet_spec` |
| positive → negative (overdraw) | `suspend` | `company_credit_status_spec`, `company_wallet_spec`, `base_service_spec` |
| negative → positive (top-up/grant) | `active` | `company_credit_status_spec`, `company_wallet_spec` |
| `disabled` → positive | `active` | `company_credit_status_spec` |
| System company at `0` or negative | stays `active` | `company_credit_status_spec` |
| Plan grant applied | `active` | `company_subscriptions/payment_service_spec` |
| Plan expires, no next plan | `suspend` (total 0) | `company_subscriptions/auto_balance_service_spec` |
| Plan expires, next plan activates | `active` | `company_subscriptions/auto_balance_service_spec` |
| Expired plan with no Auto Balance run | plan bucket skipped | `company_credit_deduction/base_service_spec` |

### Reusable Helper

**File**: `spec/support/credit_wallet_helper.rb:1`

```ruby
# Clears the signup promo, then seeds plan/promo/main priority.
# Create an active CompanySubscription when you seed subscription_range.
snapshot = seed_random_wallet!(company)
# => { promo_start: 200..500, main_start: 200..500, subscription_start: 0 }
snapshot = seed_random_wallet!(company, promo_range: 300..600, main_range: 300..600, subscription_range: 300..600)

create(:customer, company: company)   # charges pending, wallet untouched
expect(company.company_wallet.reload.pending_resource_credits(:customer)).to eq(RESOURCE_USAGE_RATES[:customer])
CompanyResourceUsageSettlementJob.perform_now
expect(company.company_wallet.reload.promo_credit_balance).to eq(snapshot[:promo_start] - RESOURCE_USAGE_RATES[:customer])
```

For specs that need a zero wallet without the signup bonus:
`create(:company, :without_signup_promo)`. The trait clears all three balances and
sets the company to `suspend`; any subsequent `add_to!`/`add_credits!` returns it
to `active`.

Plan-focused specs live in
`spec/services/company_subscriptions/`, `spec/models/company_subscription_spec.rb`,
and the read-only feature scenarios in Billing/Usage/Dashboard. The Auto Balance
job is covered by `spec/jobs/company_subscriptions/auto_balance_job_spec.rb`.

Auto-loaded via `spec/rails_helper.rb:26` (`Rails.root.glob('spec/support/**/*.rb')`), so no per-file `require` needed — works for `type: :feature` (js), `:request`, and `:job`.

### The Full E2E Chain (Redis → DB)

This is the canonical pattern proven in `spec/features/companies/credit_deduction_e2e_spec.rb:1`:

```
create branch via UI (after_commit → credit_cache INCRBY) → assert pending_resource_credits
  → CompanyResourceUsageSettlementJob.perform_now (claim → wallet deduct → usage rows)
  → assert wallet balances / CompanyDailyUsage h<HH> / CompanyMonthlyUsage d<DD> / pending 0
```

Pending assertions are relative or cleared first (`claim_resource_usage!` discard per type): company setup itself charges its owner employee + seeded branch. See `docs/ATOMIC_PURPOSE.md` § Hot Path Rule for both counter-drain patterns (storage `credit_usage` hourly; resource pending every 5 minutes).

---

## 8. File Reference

| File | Purpose |
|------|---------|
| `app/models/concerns/resource_usage_chargeable.rb` | `after_commit` charge callback for priced models (Branch/Employee/Customer/Product/Stock/Service/Facility/Event) |
| `app/services/company_credit_deduction/base_service.rb` | Epic service: priority deduction core (`#call` live + `.deduct_amount` settlement) |
| `app/services/company_credit_deduction/resource_usage_service.rb` | Hot path: pending INCRBY via wallet wrappers, bulk charge, `without_charging`, rescue-log |
| `app/services/company_credit_deduction/resource_settlement_service.rb` | Claim → aggregated deduction → daily/monthly; release on failure |
| `app/jobs/company_resource_usage_settlement_job.rb` | 5-minute sweep over the pending set under the single-runner lock |
| `config/initializers/cache.rb` (`Rails.credit_cache`) | Credit Redis tier: settlement lock store (no namespace — `CacheKeyService` owns key strings verbatim, ready to repoint to a dedicated Redis instance); pending counters are Kredis in the same Redis |
| `app/services/company_credit_deduction/storage_usage_service.rb` | Storage-rent deduction at an explicit computed cost (live path) |
| `app/jobs/counter_usage_job.rb` + `app/services/storage/counter_service.rb` | Daily storage scan: SUM(file_size) → audit log → storage-rent deduction |
| `app/models/company_storage_usage_log.rb` | One audit row per company per scan slot, with rate snapshots |
| `app/models/company_wallet.rb` | Three-balance wallet: `add_to!` / `deduct_up_to!` / `deduct_from!` / `add_credits!`; plan write-off + auto-balance; status sync; Resource Usage pending counters/set/lock wrappers |
| `app/models/company_wallet_log.rb` | Audit log with `balance_type` enum (`main` / `promo` / `subscription`) + settlement `metadata` breakdown |
| `app/models/company_subscription.rb` | Plan term/grant/queue record; statuses, bonus math, plan catalog lookup |
| `app/services/company_subscriptions/queue_service.rb` | Latest live active/scheduled tail; next start |
| `app/services/company_subscriptions/purchase_service.rb` | Pending plan purchase chain + gateway initiation |
| `app/services/company_subscriptions/payment_service.rb` | Activate now or schedule after the queue tail |
| `app/services/company_subscriptions/auto_balance_service.rb` | Close expired plan, forfeit remainder, activate next grant |
| `app/jobs/company_subscriptions/auto_balance_job.rb` | 5-minute boundary sweep |
| `app/models/company.rb` | `COMPANY_WORKFLOW_STATUS`, `suspended?`, `sync_credit_status!`, `active_company_subscription`, signup promo, suspension cache |
| `app/controllers/concerns/companies/suspended_company_concern.rb` | Web HTML redirect / JSON 403 |
| `app/controllers/concerns/mobile/companies/suspended_company_concern.rb` | Mobile 403 page |
| `config/initializers/constants.rb` | `RESOURCE_USAGE_RATES`, `RESOURCE_USAGE_SETTLEMENT_*`, `COMPANY_WORKFLOW_STATUS`, `SIGNUP_PROMO_CREDITS`, `COMPANY_SUBSCRIPTION_PLANS` |
| `db/migrate/20261209000003_create_company_subscriptions.rb` | Wallet plan balance, order plan snapshots, subscription table/indexes |
| `spec/support/credit_wallet_helper.rb` | **Reusable `seed_random_wallet!` helper (plan/promo/main randomization)** |
| `spec/services/credit_deduction_boundary_spec.rb` | Mechanical guard: only the two allowlisted deduction chains move wallet money |
| `spec/services/company_credit_deduction/base_service_spec.rb` | Priority/deduction/metering coverage |
| `spec/services/company_credit_deduction/resource_usage_service_spec.rb` | Hot-path charge, bulk, suppression, suspended-charges, failure rescue |
| `spec/services/company_credit_deduction/resource_settlement_service_spec.rb` | Claim/aggregate/release, breakdown metadata, no double-charge |
| `spec/jobs/company_resource_usage_settlement_job_spec.rb` | Pending-set sweep, lock exclusion |
| `spec/models/resource_usage_chargeable_spec.rb` | Callback: create charges, update/rollback don't |
| `spec/services/company_credit_deduction/concurrency_spec.rb` | Concurrent plan deduction clamp |
| `spec/requests/companies/credit_deduction_spec.rb` | Dashboard request is free (balances/counter/pending untouched, no `access_cost`) |
| `spec/features/companies/company_subscriptions/auto_balance_spec.rb` | Plan boundary E2E (read-only display) |
| `app/services/system_referrals/allocate_service.rb` | System referral allocation: pool → company promo wallet (`add_to!`, `source:` allocation ledger row) — money IN only |
| `app/jobs/system_referrals/daily_grant_job.rb` | Daily grant of referral pools once the referred user becomes a company owner (no wallet writes) |
| `app/controllers/companies/usage_controller.rb` | Usage page: wallet/daily/monthly JSON + always-on Resource Logs / Storage Logs feeds |
| `spec/features/companies/usages/show_spec.rb` | Usage-page toggle + plan-card E2E |
| `spec/features/companies/dashboards/index_spec.rb` | Dashboard page-access-is-free scenarios + plan display |
| `spec/features/companies/credit_deduction_e2e_spec.rb` | **E2E js:true — UI create → credit_cache pending → settlement → wallet + Daily/Monthly** |

---

## 9. See Also

- `docs/ATOMIC_PURPOSE.md` — the credit chain (`CompanyTransaction → CompanyInvoice → CompanyOrder → CompanySubscription → CompanyWallet`) and the atomic-purpose pattern; the wallet's per-balance entry points are called by `CompanyCreditDeduction::*` services
- `docs/MONEY_FLOW.md` — the two money vocabularies and the company-paid credit chain
- `docs/CONSTANTS.md` — constant conventions (`RESOURCE_USAGE_RATES` is the single source of resource prices; `COMPANY_SUBSCRIPTION_PLANS` is the plan catalog)
- `docs/CREDIT_DEDUCTION_REFACTOR_PLAN.md` — the refactor plan this design was implemented from (locked decisions, inventory, verification)

---

*End of document*
