# Atomic Purpose Pattern

> The credit system's architecture guide. Follow this pattern for any new
> money/credit/usage model.

## The Principle

**A model owns exactly ONE responsibility and never mutates itself — its state
changes only through relation-business models.**

Two consequences:

1. **One purpose per model** — documented in a top-of-file header comment
   (what / why / how / main associations). If a model is doing two jobs, split
   it.
2. **No self-mutation** — business code never calls `record.update!(...)` to
   drive a money flow. State transitions happen through the chain below.

## The Chain

Money events flow strictly top-down. Each record is mutated only by the record
above it:

```
CompanyTransaction  (money movement / gateway entry — created externally)
        │  after_create / after_destroy :sync_invoice_payment_status
        ▼
CompanyInvoice      (the bill — payment_status DERIVED from transaction sum, never set directly)
        │  after_update :complete_order_if_paid! (only when status BECAME paid)
        ▼
CompanyOrder        (the deal — money tier / plan → credits; complete! guarded/idempotent)
        │  top-up: wallet.add_credits!      subscription: CompanySubscriptions::PaymentService
        ▼
CompanySubscription (the plan term — pending → scheduled/active → expired)
        │  Auto Balance: forfeit old remainder + grant the next plan
        ▼
CompanyWallet       (stores balance NUMBERS only — subscription/promo/main — no business logic)
```

Rules:

- **Callbacks only for rare money events.** The chain above is the ONLY place
  callbacks are allowed. The hot usage path NEVER uses callbacks.
- **Every link is idempotent-guarded.** `CompanyOrder#complete!` no-ops when
  already completed; the invoice only completes once (`saved_change_to_payment_status?`);
  `CompanySubscriptions::PaymentService` no-ops for an already active/scheduled plan.
- **Wallet atomicity.** Every mutation runs inside `with_lock` (transaction +
  row-level `FOR UPDATE`) so concurrent deductions serialize on the wallet row.
  Plan and promo deductions clamp inside the lock via `deduct_up_to!`; main uses
  `deduct_from!` and absorbs the remainder (and may go negative by design).
- **Usage deduction flows through `CompanyCreditDeduction::*` services** (see `docs/CREDIT_DEDUCTION.md`).
  The chain above handles money IN; the `CompanyCreditDeduction::BaseService`
  hierarchy handles credit OUT (deduct plan → promo → main, allowing a negative
  main balance) on exactly two paths: Storage Usage live daily, and Resource
  Usage settled every 5 minutes from `credit_cache` pending counters.
- **Plan expiry is a lifecycle write-off, not usage.** Only
  `CompanySubscriptions::AutoBalanceService` (and the activation path in
  `PaymentService` for a stale bucket) may call
  `CompanyWallet#expire_subscription_credits!` / `#auto_balance_subscription!`.
  It writes `CompanyWalletLog` rows but never calls `record_credit_usage!` or
  `CompanyCreditDeduction::*`.
- **Wallet money OUT has exactly two paths** (boundary spec allowlist): storage
  rent (`CounterUsageJob` → `Storage::CounterService` → `StorageUsageService`,
  daily, bytes are passive state the company owns) and Resource Usage settlement
  (`CompanyResourceUsageSettlementJob` → `ResourceSettlementService` → `BaseService.deduct_amount`).
  Record *creation* is not deduction: the `ResourceUsageChargeable` after_commit
  callback increments a Redis pending counter on any creation path (controllers,
  jobs, seeds, imports) — suspended companies charge too (friendly policy).
  Imports may only bulk-charge pending once per run. Auto Balance remains the
  one scheduled job allowed to move plan credits out as a lifecycle write-off.

## The Hot Path Rule (usage tracking)

Per-action credit consumption is too hot for DB writes. Two accumulator patterns coexist:

```
Storage Usage:  StorageUsageService → company.record_credit_usage!(10)   Kredis INCR
                CompanyUsageSyncJob (hourly) → drain counter → DB slots
Resource Usage: after_commit create → wallet.charge_resource_usage!        credit_cache INCRBY
                CompanyResourceUsageSettlementJob (5 min) → claim (decrement-first)
                  → ONE wallet deduction + daily/monthly slots
Reads: today = DB total + unsynced Redis delta(s); past = DB only
```

Resource pending counters live on `CompanyWallet` (`resource_pending_<type>` per `RESOURCE_USAGE_RATES` key, keys via `CacheKeyService.company_resource_pending`), with a global `credit:pending_companies` set so settlement iterates only indebted companies. Claim discipline differs from the storage drain on purpose: settlement deducts **money**, so it claims decrement-first under a single-runner lock and releases on failure — a crash loses charges (free), never duplicates. The storage counter drain keeps its decrement-after-read accumulator semantics.

- One counter per company, declared with the **`kredis_counter` DSL** (never raw
  `Kredis.counter`, no hardcoded keys — the DSL generates
  `companies:<id>:credit_usage`):
  ```ruby
  kredis_counter :credit_usage
  ```
- Access goes through model wrapper methods only — see `docs/KREDIS.md`
  (`record_credit_usage!` / `credit_usage_delta`; callers never touch the proxy).
- The counter is a **plain accumulator — it only counts and resets**. It is
  agnostic to the sync job's period: whatever accumulated since the last run is
  drained into the DB (CompanyDailyUsage h<drain hour>, CompanyMonthlyUsage
  d<drain day>) and reset to 0. A coarser schedule (2h, 4h, …) only coarsens
  hour-slot attribution — it never loses or double-counts data; the DB is
  always cumulative (e.g. drain at 2H: counter 500 → DB 500; drain at 6H:
  counter 400 → DB 900).
- Recording/reading goes through the model helpers:
  `company.record_credit_usage!(credits)` and `company.credit_usage_delta`.
- `CompanyDailyUsage`/`CompanyMonthlyUsage` persist snapshots; their metadata is
  accessed ONLY through `hour_usage`/`day_usage` helpers (store_accessor), and
  their `total_credits` column (a denormalized slot sum, maintained by the
  helpers) is the debug aid for verifying drained totals.
- Counters are DELTAS since the last sync — after draining, reset with
  `counter.decrement(by: delta)` (never `reset`/`del`, which could wipe a delta
  written by another process in between).

## Conventions (all credit tables)

| Rule | Detail |
|------|--------|
| System Fields block | `lifecycle_status`, `workflow_status`, `business_type`, `expiration_date`, `metadata`, `discarded_at` (indexed), `permission_resource_name` |
| One jsonb column | `metadata` only — never add a second jsonb column |
| BIGINT amounts | All money/credit columns are `t.bigint` |
| Constants | Centralized in `config/initializers/constants.rb` (see `docs/CONSTANTS.md`) |

## How to Extend

| Task | What to do |
|------|------------|
| New priced resource type | Add key to `RESOURCE_USAGE_RATES` + `include ResourceUsageChargeable` in the model (see `docs/CREDIT_DEDUCTION.md` §6) |
| New computed-cost deduction | New `CompanyCreditDeduction::*` service + boundary-spec allowlist entry — a boundary change, documented first |
| New purchase tier | Add `{ money_cents => credits }` entry to `CREDIT_RATES[country]` |
| New subscription plan | Add a country/term entry to `COMPANY_SUBSCRIPTION_PLANS`, set `enabled: true`, and let `PurchaseService` read it. Monthly is the only enabled term today. |
| New money flow | Place the model in the chain with ONE purpose; wire it through the model above it |
| New usage metric | Add a Kredis counter key + a persisted usage model with store_accessor helpers |
| Storage billing | `CounterUsageJob` → `Storage::CounterService` → `CompanyCreditDeduction::StorageUsageService`; audit rows in `CompanyStorageUsageLog` |
| Resource Logs detail | Written by `ResourceSettlementService` one row per settlement scan, per-type breakdown in `metadata` (see `CompanyUsageLog`); always on, no toggle |
