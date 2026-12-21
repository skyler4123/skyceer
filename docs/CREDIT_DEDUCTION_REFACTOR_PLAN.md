# Credit Deduction Refactor — Implementation Plan

> Self-contained plan (from `docs/PLAN_TEMPLATE.md`). Companion docs to update in the same change: `docs/CREDIT_DEDUCTION.md`, `docs/ATOMIC_PURPOSE.md`, `docs/CACHE.md`, `docs/KREDIS.md`, `docs/MONEY_FLOW.md`, `docs/MODEL_CALLBACKS.md`, chatbot Usage/Billing/Dashboard page docs (+ corpus version bump), `ai_stream/docs/chatbot/_meta/ingest.yml`.

## 1. Goal

Split credit usage into two types. **Storage Usage** (existing daily scan, full audit) stays. **Resource Usage** charges a flat price when a priced resource record is created (branch/employee/customer/product/stock), accumulated live in Redis (`Rails.credit_cache`) and settled into the wallet by a 5-minute job. Page access (dashboard) becomes free. Requests stay fast: creation costs one Redis INCRBY after commit, no DB wallet lock. The app is unreleased; DB will be reset, so breaking renames are free.

## 2. Locked decisions

| Decision | Choice |
|---|---|
| Friendly policy | No balance check before create; ≤5 min delay before suspension/no-balance enforcement is acceptable. Suspended behaviour in FE/controller (redirect/403) unchanged. |
| Charge trigger | `after_commit on: :create` in a shared concern on priced models. Never controller, never balance check. |
| Safety priority | Never double-charge > never free. Decrement-first claim, single-runner lock, rescue-and-log on Redis failure (no live fallback — ambiguous INCR could double-charge). |
| Seeds/demo | Charged too (callback fires for seed-created records). Signup promo 1,000,000 absorbs seeding + demo cost. |
| Imports | Per-row callbacks suppressed; bulk charge once at run end (`count × price`, one INCRBY per type). Partial import records created before a crash undercharge (accepted). |
| Suspended companies | Callback and settlement ignore `workflow_status`. Jobs creating resources for suspended companies still charge; main balance goes further negative (existing bucket rules: plan/promo clamp, main absorbs). Settlement iterates the pending-companies set, NOT `Company.for_background_jobs` (that scope stays for storage sync, storage scan, promo matcher, attendance simulator). |
| Numbers | All in `config/initializers/constants.rb`: `RESOURCE_USAGE_RATES`, settlement interval/batch/lock TTL. |
| Page access | Free. Delete dashboard `IndexService`, controller DSL, `access_cost` payload + FE label. |

## 3. Current state

- Only wired deduction: `DashboardsController#index` via `Companies::CreditDeductionConcern` after_action → `CompanyCreditDeduction::BaseService` (live DB `with_lock`, wallet-log rows, Kredis `credit_usage` counter drained hourly by `CompanyUsageSyncJob` to daily/monthly).
- `CompanyCreditDeduction::StorageUsageService` (daily, CounterUsageJob) reuses BaseService. No `CreditDeduction` model exists; audit lives in `CompanyWalletLog`, opt-in `CompanyUsageLog`, `CompanyDailyUsage`/`CompanyMonthlyUsage`, `CompanyStorageUsageLog`.
- `CREDIT_USAGE_RATES = { create_order: 10, access_dashboard: 2, create_customer: 7 }`.

## 4. Target behaviour

- Create priced resource → after_commit → `ResourceUsageService.charge` → `CompanyWallet#charge_resource_usage!` (Kredis counter per type + pending-companies set member). Unknown/unpriced type = no-op. Failure = log warn, never raise (creation already committed).
- Usage page: `today_total = settled daily DB + credit_usage_delta (storage unsynced) + pending resource total`; wallet payload adds `pending_resource_credits`, per-type breakdown, `effective_total_credit_balance = DB total − pending`.
- `CompanyResourceUsageSettlementJob` (recurring.yml `every 5 minutes`, Redis lock via `Rails.credit_cache`): per pending company, claim per type (read → decrement-first; DB failure → re-increment), one aggregated wallet deduction via `BaseService.deduct_amount` (plan → promo → main, `action_type: "resource_usage"`, `CompanyWalletLog` metadata breakdown), add settled total to daily/monthly usage directly (no `credit_usage` counter for resources), refresh pending-set membership (remove-then-recheck-readd to avoid stranding concurrent charges).

## 5. Data/backend contract

- `RESOURCE_USAGE_RATES = { branch: 1_000, employee: 100, customer: 50, product: 50, stock: 50 }` (keys = resource types; also the pending-counter suffixes and `CompanyUsageLog.action_type` values).
- `CompanyUsageLog::VALID_ACTION_TYPES` = rates keys + `top_up deduction storage_usage resource_usage`.
- Kredis keys (CacheKeyService, six-line contract): `companies:<id>:resource_pending:<type>` counters on CompanyWallet; `credit:pending_companies` set; settlement lock key in `Rails.credit_cache` (new Redis store, namespace `credit`).
- `CompanyWalletLog.metadata` carries `{ breakdown: { employee: { credits:, count: } }, total_credits: }` per settlement (wallet deduct methods gain optional `metadata:`).

## 6. Shared helpers / new modules

| Module | Responsibility |
|---|---|
| `ResourceUsageChargeable` concern | `after_commit on: :create` → `ResourceUsageService.charge`; thread-local suppression checked here |
| `CompanyCreditDeduction::ResourceUsageService` | price lookup, charge/charge_bulk, `without_charging`, opt-in usage-log row, rescue-log |
| `CompanyCreditDeduction::ResourceSettlementService` | claim → `BaseService.deduct_amount` → daily/monthly; release on failure |
| `CompanyWallet` wrappers | pending counters/set/lock class methods — only place touching kredis proxies / credit_cache lock |
| `BaseService.deduct_amount` | extracted priority-deduction core shared by live path and settlement |

## 7. Implementation steps

1. Constants + CacheKeyService keys + `Rails.credit_cache` + wallet pending wrappers (TDD: wallet/service specs).
2. `BaseService` refactor: `deduct_amount`, `metadata:` on wallet deduct methods (suite: base_service_spec, storage specs green).
3. `ResourceUsageService` + concern + include in Branch/Employee/Customer/Product/Stock; `docs/MODEL_CALLBACKS.md` rows.
4. `ResourceSettlementService` + job + recurring.yml entry; boundary spec allowlist = settlement + storage chains only.
5. Imports bulk charge (suppress per-row in `Imports::RunService`, charge created count at end).
6. Remove dashboard deduction: controller DSL + `CreditDeductionConcern` include/file, `IndexService` files, overview `access_cost`, FE "Access fee" lines, dictionary cleanup.
7. UsageController pending payload + FE hint copy (dictionary entries with VI).
8. Rewrite old specs (request/feature/e2e/overview/usage-log), docs, chatbot corpus bump + `bin/check_chatbot_docs --strict --verify-index`.

## 8. Tests

- Feature (primary): usage page shows pending in Used Today after creating a customer; after settlement job, wallet reflects deduction. Dashboard visit deducts nothing. Logging window records a customer charge.
- Model/service: charge increments counter+set; suspended charges; suppression; settlement bucket priority + breakdown metadata + daily/monthly; second run no double-charge; failure re-increments pending; job lock blocks concurrent run.
- Request: dashboard JSON free (wallet + counter unchanged, no `access_cost`/`credit_warning` keys).

## 9. Verification

```bash
IS_LOCAL=true bundle exec parallel_rspec -n 14 spec/features/companies/usages/show_spec.rb spec/features/companies/dashboards/index_spec.rb
IS_LOCAL=true bundle exec parallel_rspec -n 14 spec/services/company_credit_deduction spec/jobs/company_resource_usage_settlement_job_spec.rb spec/requests/companies/credit_deduction_spec.rb
bin/rubocop && bin/check_colors --strict && bin/brakeman --no-pager && bin/check_chatbot_docs --strict --verify-index
```

## 10. Risks / out of scope

- Redis loss of pending counters = undercharge only (never double). Counter keys are data-bearing, no TTL.
- Settlement claim→deduct crash window loses one window's charges (friendly, accepted).
- Auto-created records charge too (e.g. `StockResolver` creating a Stock row).
- Import rollback does not refund charges (credits consumed by creation work).
- Out of scope: pricing new resource types (add a rate key later = no-op until priced), refunds on destroy, per-record audit list at settlement (aggregated breakdown only), merging `CompanyUsageSyncJob` (still drains storage counter).
