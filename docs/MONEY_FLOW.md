# Money Flow Architecture — The Absolute Rules

> **Status**: Live. This document defines how money moves in the **credit era**. The B2B paid-feature billing system (BillingContract/BillingResource/feature gating/settlement/circuit-breaker) was removed in `404053ca` (2026-08-12). Company → the app money now flows through the **credit chain** (`CompanyOrder → CompanyInvoice → CompanyTransaction → CompanyWallet`, see `docs/ATOMIC_PURPOSE.md`), and company → customer money flows through the **commerce chain** (`Order → Invoice → Transaction → PaymentMethod`). Both follow the same canonical rule: **every cent that moves must leave a trail** — no orphan money, no direct status flips.

---

## 1. Purpose

The app has two distinct domains where money moves:

| Domain | Direction | What Happens |
|--------|-----------|--------------|
| **Credit (B2B)** | Company → the app | The company pays the app **in credits** for platform consumption (dashboard access, order creation, customer creation, ...) and tops up its wallet with money |
| **Commerce (B2C)** | Customer → Company | The company charges its customers for goods and services via POS |

Both domains follow **the same canonical chain** of models and the same derivation rule. The rule is simple: **every cent that moves must leave a trail** — from order to invoice to transaction to payment method to balance. No orphan money, no direct status flips.

---

## 2. Naming Convention — The Two Money Vocabularies

The app uses distinct prefixes to separate system-controlled money models (company pays the app) from company-scoped business models (customer pays company).

### Credit Chain (Company → the app) — `Company*` Prefix

Models prefixed with `Company*` form the **pay-as-you-go credit chain**. They are company-scoped but platform-governed — the company tops them up, the deduction services draw them down.

| Model | Purpose |
|-------|---------|
| `CompanyOrder` | The deal — money tier → credits (`CREDIT_RATES[country]`) or a subscription plan (`kind: :subscription`), rate snapshot; `complete!` idempotently credits the wallet or hands a subscription to `PaymentService` |
| `CompanySubscription` | The plan term — grant, bonus, queue position, status, expiry, `credits_expired`; one active, paid scheduled plans wait in time order |
| `CompanyInvoice` | The bill — `payment_status` **derived** from transaction sum, never set directly |
| `CompanyTransaction` | The ledger entry + **sole gateway interface** — created pending, completed by webhook |
| `CompanyWallet` | Stores balance **numbers only** (main/promo/subscription) — no business logic |
| `CompanyPaymentMethod` | B2B payment method used by `CompanyTransaction` (Mock QR / Mock Redirect / cash) |
| `CompanyWalletLog` | Audit trail — every balance mutation with before/after snapshots + `balance_type` (`main` / `promo` / `subscription`) |
| `CompanyUsageLog` | Opt-in per-action detail rows (why a balance moved) |
| `CompanyDailyUsage` / `CompanyMonthlyUsage` | Metered usage snapshots (hourly / daily slots) |

### Commerce Chain (Customer → Company) — no prefix

Company-facing business models have **no prefix**. They are per-company and controlled by the company.

| Model | Purpose |
|-------|---------|
| `Order` | Customer purchase (pending → paid), `workflow_status` tracks state |
| `OrderAppointment` | Line items — polymorphic link to chargeable resources, price snapshot |
| `Invoice` | Bill to customer — `payment_status` **derived** from transaction sum |
| `Transaction` | Payment audit row + **sole gateway interface** — `price_cents`, `payment_method_id`, `status` pending/completed/failed |
| `PaymentMethod` | Global catalog — how money moves (qr / redirect / cash) |
| `PaymentMethodAppointment` | Per-tenant link (company-level / branch-level) with merchant identity |

### Why the Distinction Matters

```
CompanyOrder.first
# => #<CompanyOrder:0x... company_id: "abc-123", money_amount_cents: 50000, credit_amount: 500000>
# ↑ the rate tier: company pays for credits

Order.first
# => #<Order:0x... company_id: "abc-123", workflow_status: "pending">
# ↑ The company's own customer sale
```

The two chains never cross. A `CompanyOrder` is not a thing the company sells — it is a thing the **company buys from the app**. An `Order` is not metered — it is the company's own business record.

---

## 3. The Canonical Chains

### 3.1 The Credit Chain (B2B — company pays the app)

```
  Top-up (money in)                     Deduction (credits out)
  ─────────────────                     ─────────────────────
CompanyOrder (money tier → credits)     Resource create → credit_cache pending
      │                                  │  settlement job (5 min): claim → deduct
      │ subscription kind                │  plan (if live) → promo → main (may go negative)
      ▼                                  │  Storage daily: live deduction + record_credit_usage!
CompanySubscription (plan term)          ▼
      │  pending → scheduled/active  CompanyWallet (subscription/promo/main)
      │  Auto Balance replaces bucket     │  company_wallet_logs (audit)
      ▼                                  │  company_usage_logs (Resource Logs detail)
CompanyInvoice (the bill)                │
      │  payment_status DERIVED          │
      ▼                                  ▼
CompanyTransaction (gateway entry)   Settlement + UsageSync jobs → CompanyDailyUsage / MonthlyUsage
      │  status: pending → completed
      ▼
CompanyWallet (add_credits! / plan grant)
```

Rules (see `docs/ATOMIC_PURPOSE.md`):
- Each record is mutated **only** by the record above it.
- `CompanyInvoice.payment_status` is **derived** from `SUM(company_transactions.money_amount_cents)` of `completed` payment transactions — never set directly.
- When the invoice becomes paid, `CompanyInvoice#complete_order_if_paid!` calls `CompanyOrder#complete!` (idempotent). A top-up credits main; a subscription hands the plan to `CompanySubscriptions::PaymentService`, which activates it or schedules it after the live queue tail.
- `CompanySubscription` is a **credit plan**, not the removed feature-tier billing system. Plan credits are spent first because they expire; a scheduled plan does not reach the wallet until Auto Balance activates it.
- `CompanySubscriptions::AutoBalanceJob` (every 5 minutes) closes an expired active plan, forfeits its remaining plan bucket, and either replaces the bucket with the next paid scheduled plan's grant or leaves it at 0. It never meters usage.
- Hot usage paths are Redis-only per action: storage via the `credit_usage` Kredis counter (hourly drain), Resource Usage via per-type `credit_cache` pending counters (5-minute settlement) — no DB writes per creation.

### 3.2 The Commerce Chain (B2C — customer pays company)

```
Chargeable item (Product / Service / ...)
      │
      ▼
OrderAppointment (line item: quantity, unit_price, total_price)
      │
      ▼
Order (transaction context: customer, branch, business_type)
      │
      ▼
Invoice (bill to customer; price_cents)
      │  payment_status DERIVED from Transaction sum
      ▼
Transaction (payment record: price_cents, payment_method_id, status)
      │  created by InitiatePaymentService, completed by webhook / cash path
      ▼
PaymentMethod (global catalog — how money moves) / PaymentMethodAppointment (merchant identity)
```

Rules:
- `Invoice.payment_status` is **derived** from `SUM(transactions.price_cents)` of **completed** transactions — pending Mock QR payments never pay the invoice early.
- `Transaction` is the **sole gateway interface** — invoices and orders never talk to gateways.
- `FinalizeJob` (async) writes stock ledger, decrements balances, creates the export doc after the order is paid.
- **POS invoice total includes tax per line.** Each product/service has a
  tax code; a missing code falls back to the company default. `OrderTotalsService`
  allocates the discount proportionally across line gross, then computes tax
  per line. Tax-added lines add tax on top; tax-included lines extract it from
  the gross. The order line stores the code, name, rate, inclusive flag,
  taxable cents, and tax cents. `Invoice.price_cents = Invoice.total_cents =
  subtotal − discount + added tax`; `Invoice.tax_cents` sums all line tax, and
  `Invoice.metadata["tax_breakdown"]` groups it by code. The transaction is
  created at the invoice total, so the existing derived-paid rule is unchanged.
- **Tax is a snapshot, not a live lookup.** The order snapshots each line's tax
  at ORDER; the invoice snapshots the grouped breakdown again at pay. A later
  tax-code or Tax Config change never rewrites an open sale or a paid receipt.
- **Store Manager never moves money.** `StoreManager::SalesSummaryService`
  reads paid invoice totals and completed transaction tenders for the branch day;
  `ShiftClose` stores the cash count/variance. Payment, void and refund stay on
  POS and the order page.

---

## 4. The Absolute Rule

> **`Invoice.payment_status` (both domains) MUST be derived from the sum of its transaction records — completed transactions only.**

### Credit chain (`CompanyTransaction`)

```ruby
# app/models/company_transaction.rb
after_create  :sync_invoice_payment_status, if: :completed?
after_update  :sync_invoice_payment_status, if: :completed?
after_destroy :sync_invoice_payment_status

def sync_invoice_payment_status
  total = company_invoice.company_transactions
    .where(transaction_type: :payment, status: :completed)
    .sum(:money_amount_cents)
  new_status = total >= company_invoice.money_amount_cents ? :paid : :unpaid
  return if company_invoice.payment_status == new_status.to_s
  company_invoice.update!(payment_status: new_status)
end
```

### Commerce chain (`Transaction`)

```ruby
# app/models/transaction.rb
after_create  :sync_invoice_payment_status, if: -> { completed? && !price_cents.zero? }
after_update  :sync_invoice_payment_status, if: :completed?
after_destroy :sync_invoice_payment_status

def sync_invoice_payment_status
  total = invoice.transactions.sum(:price_cents)
  new_status = total >= invoice.price_cents ? :paid : :unpaid
  return if invoice.payment_status == new_status.to_s
  invoice.update!(payment_status: new_status)
end
```

### What This Means

| Scenario | Behavior | Enforced By |
|----------|----------|-------------|
| Create an invoice without any completed transaction | ❌ Stays `unpaid` (pending txns are silent) | `if: :completed?` gate on the callback |
| Create a transaction as `completed` (instant cash path) | ✅ Invoice auto-transitions to `paid` | `after_create` on the transaction model |
| Webhook completes a pending transaction (top-up / POS QR) | ✅ Invoice auto-transitions to `paid` | `after_update` on the transaction model |
| Destroy a transaction (refund/void) | ✅ Invoice auto-reverts to `unpaid` | `after_destroy` on the transaction model |
| Sum of completed transactions >= invoice price | ✅ Invoice is `paid` | Callback computes `total >= price_cents` |
| Set `invoice.payment_status = :paid` directly | ❌ **FORBIDDEN** — no code may bypass the derivation | Code review + convention |

### Exception: `price_cents == 0`

The commerce `Transaction` skips the derivation when `price_cents` is zero (nothing moved, nothing to record). In the credit chain, a `CompanyTransaction` with a positive `money_amount_cents` always derives.

---

## 5. Domain 1: The Credit Chain (B2B) — Company Pays the app

### 5.1 Top-Up (money in)

**Files**: `app/services/top_ups/create_service.rb`, `app/controllers/companies/top_ups_controller.rb`, `app/controllers/webhooks/payments/*`

Flow:

```
Company selects a CREDIT_RATES[country] tier + a b2b CompanyPaymentMethod
      │
      ▼
TopUps::CreateService.call
      │  (one transaction)
      ├── CompanyOrder.create!  (money_amount_cents, credit_amount, rate snapshot)
      ├── CompanyInvoice.create!(payment_status: :unpaid)
      ├── CompanyTransaction.create!(status: :pending, gateway_reference: "TOPUP_<hex>", gateway_payload: {})
      │
      └── Payments::InitiateService.new(transaction: txn).call
            │  reads CompanyPaymentMethod.strategy → GATEWAY_STRATEGY_CLASSES
            ├── mock_qr_gateway      → returns { qr_string }      (scan to pay)
            └── mock_redirect_gateway→ returns { redirect_url }   (hosted checkout)
      │
      ▼  webhook (mock bank fires async POST)
Webhooks::Payments::MockQrGatewayController / MockRedirectGatewayController
      │  validates signature + amount, finds CompanyTransaction by gateway_reference
      ▼
txn.update!(status: :completed)
      │  after_update :sync_invoice_payment_status → CompanyInvoice.payment_status = paid
      │  after_update :complete_order_if_paid!     → CompanyOrder#complete!
      │        └─ wallet.add_credits!(credit_amount)   → main balance
      ▼
WEBSOCKET.publish_event(:top_up_completed)   → frontend redirects to Usage/Billing
```

### 5.2 Deduction (credits out)

**Files**: `app/models/concerns/resource_usage_chargeable.rb`, `app/services/company_credit_deduction/*`, `app/jobs/company_resource_usage_settlement_job.rb`

Page access is free. Resource Usage charges on record creation: the model's `after_commit` increments a `credit_cache` pending counter (no DB, no balance check), and the 5-minute settlement job deducts the aggregated total:

```ruby
class Employee < ApplicationRecord
  include ResourceUsageChargeable   # after_commit → ResourceUsageService.charge
end
```

The service drains the wallet in priority order:

```
CompanyCreditDeduction::BaseService (shared core)
  ├── wallet.with_lock
  │     ├── re-read the active CompanySubscription
  │     ├── deduct plan balance first (only when active + unexpired)
  │     ├── deduct promo balance next (clamped)
  │     └── deduct main balance last (absorbs the remainder, even below zero)
  ├── if the pre-deduction balance was negative: log + recheck workflow_status
  └── record_credit_usage!(cost)   ← live storage path only; settlement writes
                                      daily/monthly rows itself
```

Wallet money OUT has exactly two allowlisted paths: daily storage rent
(`CounterUsageJob` → `Storage::CounterService` → `StorageUsageService`, live)
and Resource Usage settlement (`CompanyResourceUsageSettlementJob` →
`ResourceSettlementService` → `BaseService.deduct_amount`). Auto Balance
expires plan credits at a term boundary — a lifecycle write-off, not usage.
See `docs/CREDIT_DEDUCTION.md` for the full model and boundary.

### 5.3 The Three-Balance Wallet

**File**: `app/models/company_wallet.rb`

| Column | Purpose | Deduct order |
|--------|---------|--------------|
| `subscription_credit_balance` | Expiring plan credits (the app subscription) | **1st** (only while the plan is active) |
| `promo_credit_balance` | Promotional credits (incl. the 1,000,000-credit signup bonus) | 2nd |
| `main_credit_balance` | Purchased credits (top-ups land here) | 3rd |

`main_credit_balance` may be negative. Plan and promo are clamped non-negative.
There is no debt column; a negative total derives `workflow_status: suspend`.

Low-level mutation entry points:

```ruby
wallet.add_credits!(amount:, source:, description:)                   # top-up → main only (jobs allowed)
wallet.add_to!(balance: :promo, amount:, source:, description:)       # grant promo credits (jobs allowed)
wallet.add_to!(balance: :subscription, amount:, source:, description:) # plan grant / activation
wallet.deduct_up_to!(balance: :subscription, amount:, source:, ...)   # clamped plan deduction
wallet.deduct_up_to!(balance: :promo, amount:, source:, ...)          # clamped promo deduction
wallet.deduct_from!(balance: :main, amount:, source:, description:)   # main deduction / remainder (only via CompanyCreditDeduction two paths)
wallet.expire_subscription_credits!(source:)                          # Auto Balance only
wallet.auto_balance_subscription!(next_amount:, expired_source:, activated_source:) # Auto Balance/Payment
```

- Every mutation runs inside `with_lock` (transaction + row-level `FOR UPDATE`) — concurrent deductions serialize on the wallet row.
- Every mutation writes a `CompanyWalletLog` audit row (`balance_type` main/promo/subscription + before/after snapshots) and syncs the company status from the new total.
- `CompanyWallet#total_credit_balance` = `subscription + promo + main`.
- `CompanySubscription` records the plan term; a scheduled plan does not enter the wallet until Auto Balance activates it. `auto_renew` is inert.

### 5.4 Usage Metering (the hot path)

**Files**: `app/models/company.rb` (`kredis_counter :credit_usage`), `app/jobs/company_usage_sync_job.rb`, `app/models/company_daily_usage.rb`, `app/models/company_monthly_usage.rb`

```
Storage:  Service → company.record_credit_usage!(10)   Kredis INCR (unsynced delta)
          CompanyUsageSyncJob (hourly)                  drain counter → DB slots
Resource: after_commit create → credit_cache INCRBY       pending per type
          CompanyResourceUsageSettlementJob (5 min)     claim → wallet deduct → DB slots
Reads: today = DB total + unsynced Redis delta(s); past = DB only
```

- The storage counter is a plain accumulator — it only counts and resets; agnostic to the sync period.
- Resource pending counters are claimed decrement-first under the settlement lock (never double-charge); settled totals land in the same daily/monthly slots at drain time.
- `CompanyDailyUsage` stores hourly slots (`h0`..`h23`), `CompanyMonthlyUsage` stores daily slots (`d1`..`d31`), both with a denormalized `total_credits` column.
- Callers go through the model wrappers only (`record_credit_usage!` / `credit_usage_delta`, `CompanyWallet#charge_resource_usage!` / `pending_resource_total`) — never the Kredis proxy directly (`docs/KREDIS.md`).
- Resource Logs detail (`CompanyUsageLog`) records one row per settlement scan at settlement time, with the per-type breakdown in `metadata` — always on, no toggle.

---

## 6. Domain 2: Commerce (B2C) — Company Charges the Customer

### 6.1 How Company Resources Connect to Orders (via OrderAppointment)

Any chargeable resource — `Product`, `Service`, `SubscriptionPlan` — becomes a line item through the `OrderConcern` and the polymorphic `OrderAppointment` join table:

```ruby
# app/models/concerns/order_concern.rb
module OrderConcern
  extend ActiveSupport::Concern
  included do
    has_many :order_appointments, as: :appoint_to, dependent: :destroy
    has_many :orders, through: :order_appointments
  end
end
```

`OrderAppointment` captures the **price snapshot at time of order** (`quantity`, `unit_price`, `total_price`), so later price changes don't affect existing orders.

### 6.2 The POS Payment Chain

**File**: `docs/ORDER_PROCESSING_V1.md` — full pipeline. Summary:

```
Frontend (POS)
  │  cart (local state) → checkout (create Order) → pay (reserve stock + invoice) → finalize (async)
  ▼
Companies::OrderProcessing::V1Controller#checkout
  ├── CheckAvailabilityService   (Kredis available counter)
  ├── CreateOrderService         (Order pending + OrderAppointment line items + Walk-in customer)
  ▼
V1Controller#pay
  ├── PaymentMethodAppointment.branch_level.find_by!(id:, company_id:)
  └── InitiatePaymentService.call(order:, appointment:, discount_code?:, employee?:)
        ├── validates appointment (branch scope + active)
        ├── Discounts::ApplyService (when discount_code present — code unused → pending,
        │     amount snapshot; any later failure → discount released back to unused)
        ├── ReserveStockService   (atomic DECRBY + DB pending += qty)
        ├── Invoice.create!       (unpaid; price_cents = gross - discount.amount_cents)
        ├── Transaction.create!(status: :pending, payment_method_id, gateway_reference: "POS_<hex16>")
        │
        ├── CASH mode → CompletePaymentService.call (synchronous) → txn completed → invoice paid → order paid
        └── QR mode  → gateway call (merchant identity from appointment) → txn.gateway_payload = { qr_string }
              │
              ▼  mock bank webhook
        Webhooks::Payments::MockQrGatewayController
              ├── resolves CompanyTransaction (top-ups) first, else Transaction (POS)
              └── OrderProcessingV1::CompletePaymentService.call(transaction:)
                    ├── txn.update!(status: :completed) → derives Invoice.payment_status
                    ├── order.workflow_status = :paid
                    └── FinalizeJob.perform_later (ledger + balances + export)

pay_cancel → CancelPaymentService (release reserved stock + mark txn failed)
```

### 6.3 Multiple Payments Per Invoice

A single invoice may be paid in installments (split tender / partial payments). The derivation rule handles it:

```
Invoice # price_cents: 50_00
  ├── Transaction #1: 20_00 (completed)  → SUM = 20_00 < 50_00 → unpaid
  └── Transaction #2: 30_00 (completed)  → SUM = 50_00 >= 50_00 → paid
If #2 is refunded (destroyed) → SUM = 20_00 → reverts to unpaid
```

---

## 7. PaymentMethod: The Global Bridge

`PaymentMethod` is a **global catalog** — it does not belong to any company. It defines **how money moves** in both domains via `payment_mode` (`qr` / `redirect` / `cash` / `external_qr`) and `strategy` (maps to a gateway service class in `GATEWAY_STRATEGY_CLASSES`; system strategies such as `cash` and `external_qr` have no gateway class).

### 7.1 Two Flavors

| Model | Used by | Notes |
|-------|---------|-------|
| `CompanyPaymentMethod` | `CompanyTransaction` (credit chain / top-ups) | b2b-focused; seeded (Mock QR, Mock Redirect, Cash) |
| `PaymentMethod` | `Transaction` (POS sales) | linked to companies/branches via `PaymentMethodAppointment` |

Both share the `strategy` enum (same `GATEWAY_STRATEGIES` constant); `payment_mode` is shared except `external_qr`, which exists only on `PaymentMethod` (POS tender, not a top-up option).

### 7.2 Appointments (merchant identity)

`PaymentMethodAppointment` links a global `PaymentMethod` to a tenant scope — **Company** (default) or **Branch** — and holds the merchant bank identity (`merchant_number`, `merchant_name`, `merchant_id`) that gets embedded in QR strings (`ACC:`/`NAME:`/`MCC:` segments). This enables per-branch treasury (multi-account) or centralized treasury (single-account) routing without code changes. See `docs/PAYMENT_METHODS.md`.

### 7.3 Interaction Pattern

| `payment_mode` | Pattern | What Happens |
|----------------|---------|--------------|
| `:cash` | No gateway | Transaction completed synchronously (POS cash / wallet auto-debit) |
| `:external_qr` | No gateway, cashier-confirmed | Customer pays the store's printed QR outside the app; cashier completes synchronously at POS. Own tender in reporting — never counted as cash |
| `:qr` | Offline async | Gateway returns QR string; customer scans; bank webhook completes the transaction |
| `:redirect` | Online async | Gateway returns a hosted checkout URL; completion webhook completes the transaction |

`CompanyTransaction` / `Transaction` is created **first** with the payment method; the system uses the method to determine the gateway interaction. The gateway response always updates the transaction, never the invoice or order directly.

---

## 8. The Money Flow Tenets

These are immutable. Every developer and AI agent **must** follow them.

### Tenet 1: Transaction Is the Source of Truth

Invoice payment statuses, wallet balances, and usage are all **derived** from `CompanyTransaction` / `Transaction` records — never the other way around.

```
CompanyTransaction → CompanyInvoice.payment_status
Transaction       → Invoice.payment_status
CompanyTransaction → CompanyOrder.complete! → CompanyWallet balance
```

### Tenet 2: No Orphan Money

Every transaction **must** belong to an invoice (`company_invoice_id` / `invoice_id` is NOT NULL). Every `CompanyOrder` must link to exactly one `CompanyInvoice`. No orphan records, no dangling money.

### Tenet 3: No Direct Status Assignment

No code path may set `invoice.payment_status = :paid` directly. The only way an invoice becomes `paid` is the `sync_invoice_payment_status` callback triggered by a **completed** transaction lifecycle event.

```ruby
# ✅ CORRECT
txn.update!(status: :completed)   # → callback derives → paid

# ❌ FORBIDDEN
invoice.update!(payment_status: :paid)
```

### Tenet 4: Full Audit Trail

Every wallet mutation writes a `CompanyWalletLog` (`balance_type`, before/after snapshots, source, description). Every completed transaction records `money_amount_cents`/`price_cents`, `currency`, `gateway_reference`, and `gateway_payload` — enough to reconstruct financial state without external systems.

### Tenet 5: PaymentMethod Is the Final Link

Every money flow terminates at a `PaymentMethod` (or `CompanyPaymentMethod`) that defines the transfer mechanism: `:qr` (scan & pay), `:redirect` (hosted page), `:cash` (manual receipt).

### Tenet 6: Money Flows Through the Chain, Never Direct Writes

No service, controller, or job may write a wallet balance directly (`wallet.update!(main_credit_balance:)`). Credits move only through `CompanyOrder#complete!` → `wallet.add_credits!` (money in) and `CompanyCreditDeduction::*` → `wallet.deduct_from!`/`add_to!` (money out).

### Tenet 7: Transaction Is the Sole Gateway Interface

Only `CompanyTransaction` (top-ups) and `Transaction` (POS) communicate with external payment gateways. Invoices and orders never talk to gateways.

---

## 9. Enforcement Mechanisms

### 9.1 Callback Pattern (both transaction models)

```ruby
after_create  :sync_invoice_payment_status, if: :completed?            # (credit) / if completed && !price_cents.zero? (commerce)
after_update  :sync_invoice_payment_status, if: :completed?
after_destroy :sync_invoice_payment_status
```

Plus, in the credit chain:

```ruby
# CompanyInvoice
after_update :complete_order_if_paid!, if: :saved_change_to_payment_status? && paid?
```

### 9.2 Invoice-Level Guard

The invoice models never expose a public path to set `payment_status` — enforcement is architectural convention + code review. No service, controller, or job calls `invoice.update!(payment_status:)`.

### 9.3 Spec Requirements

Every money-moving feature test must assert derivation, not assignment:

```ruby
# Credit chain
expect(invoice.reload.payment_status).to eq("paid")
expect(invoice.company_transactions.sum(:money_amount_cents)).to be >= invoice.money_amount_cents
expect(company.company_wallet.reload.main_credit_balance).to eq(expected_main)

# Commerce
expect(invoice.reload.payment_status).to eq("paid")
expect(invoice.transactions.sum(:price_cents)).to be >= invoice.price_cents
```

### 9.4 What to Check in Code Review

| Smell | Problem |
|-------|---------|
| `invoice.update!(payment_status: :paid)` | ❌ Direct status assignment |
| `wallet.update!(main_credit_balance: ...)` outside the chain/deduction services | ❌ Direct balance write |
| `Transaction.create!` without `price_cents` / `CompanyTransaction` without `money_amount_cents` | ❌ No monetary value |
| Transaction without a payment method | ❌ Can't tell HOW money moved |
| `Invoice.gateway_call()` or `Order.gateway_call()` | ❌ Only transactions talk to gateways |
| Creating an invoice with no transaction in the same flow | ❌ Orphan invoice — never becomes paid |

---

## 10. Current Implementation Status

| Component | Status | Notes |
|-----------|--------|-------|
| **Credit chain** (`CompanyOrder → CompanyInvoice → CompanyTransaction → CompanyWallet`) | ✅ Complete | `docs/ATOMIC_PURPOSE.md` |
| **Two-balance wallet** (`main`/`promo`, negative allowed, `with_lock` atomicity, wallet logs) | ✅ Complete | `app/models/company_wallet.rb` |
| **Top-up** (Mock QR + Mock Redirect gateways, webhooks, WS `top_up_completed`) | ✅ Complete | `app/services/top_ups/create_service.rb` |
| **Deduction** (`CompanyCreditDeduction::*`, plan→promo→main) | ✅ Complete | Two allowlisted paths: Resource Usage (create → `credit_cache` pending → 5-min settlement) + daily storage rent (`CounterUsageJob`, live). Page access free. |
| **Company suspension** (derived `workflow_status`, hard web/API/mobile block, ram_cache boolean) | ✅ Complete | `docs/CREDIT_DEDUCTION.md` §4–5 |
| **Usage metering** (Kredis delta → `CompanyUsageSyncJob` → Daily/Monthly) | ✅ Complete | `docs/ATOMIC_PURPOSE.md` Hot Path Rule |
| **Resource Logs** (`CompanyUsageLog`, one settlement-written row per scan, breakdown in metadata) | ✅ Complete | Always-on card on the Usage page, no toggle |
| **POS Order Processing V1** (checkout → pay → finalize, cash + Mock QR) | ✅ Complete | `docs/ORDER_PROCESSING_V1.md` |
| **PaymentMethod / PaymentMethodAppointment** (global catalog + merchant identity) | ✅ Complete | `docs/PAYMENT_METHODS.md` |
| **Commerce Invoice/Transaction derivation** | ✅ Complete | `Transaction` `status` enum + completion-gated `sync_invoice_payment_status` |
| **Real gateways** (MoMo / ZaloPay / VNPay / Stripe) | ⬜ Future | Mock strategies (`mock_qr_gateway`, `mock_redirect_gateway`) stand in |

---

## 11. Complete Lifecycle Scenario

This example traces a company through a full credit cycle — from consuming actions through top-up.

```
Day 1:  Company active, wallet promo_balance 1,000,000, main_balance 0
        (SIGNUP_PROMO_CREDITS)

09:00   Dashboard visit
        → free (page access never deducts)

09:05   Customer creation
        → after_commit charge: credit_cache pending customer += 50 (visible instantly on Usage page)

09:10   Branch creation
        → after_commit charge: credit_cache pending branch += 1,000

09:15   Settlement job runs: claim 1,050 → promo -1,050
        → wallet logs with breakdown {customer: 50, branch: 1,000}; daily/monthly += 1,050

Wallet now: promo 998,950, main 0 (signup promo 1,000,000 − 1,050)

Week 2:  Company consumes aggressively; promo drains to 0; main 0
         → the next settlement subtracts the full amount from main: 0 - 1,050 = -1,050
         → no warning on this first overdraw; workflow_status derives suspend
         → web requests now redirect to Top Up; JSON/mobile return 403

If a deduction somehow reaches the service while the balance is already negative:
  → Rails.logger.warn("[CompanyCreditDeduction] deduction while negative ...")
  → workflow_status is rechecked → suspend

Owner recovers from the Top Up page
  → selects CREDIT_RATES tier (e.g. $5.00 → 500,000 credits)
  → selects Mock QR method
  → scans QR with banking app → mock bank webhook
  → CompanyTransaction completed → invoice paid → order complete! → wallet.add_credits!(500,000)
  → main balance becomes positive; workflow_status returns to active
  → top_up_completed WS event → redirected to Usage
```

---

## 12. File Reference

| File | Purpose |
|------|---------|
| `app/models/company_order.rb` | Credit deal — `complete!` idempotent wallet credit |
| `app/models/company_invoice.rb` | Credit bill — `payment_status` derived + `complete_order_if_paid!` |
| `app/models/company_transaction.rb` | Credit ledger + gateway entry — `sync_invoice_payment_status` |
| `app/models/company_wallet.rb` | Multi-balance wallet — `add_credits!` / `add_to!` / `deduct_up_to!` / `deduct_from!` / plan write-off |
| `app/models/company_subscription.rb` | Plan term/grant/queue record; monthly/quarterly/semiannual plan catalog |
| `app/models/company_payment_method.rb` | B2B payment method for the credit chain |
| `app/models/transaction.rb` | POS payment audit row — `sync_invoice_payment_status` (completed-gated) |
| `app/models/invoice.rb` | Customer bill — `payment_status` derived |
| `app/models/payment_method.rb` | Global payment gateway registry (`payment_mode`, `strategy`) |
| `app/models/payment_method_appointment.rb` | Company/branch link + merchant identity + lifecycle cascade |
| `app/services/top_ups/create_service.rb` | Creates the top-up chain + initiates gateway |
| `app/services/company_subscriptions/purchase_service.rb` | Creates the subscription purchase chain + initiates gateway |
| `app/services/company_subscriptions/payment_service.rb` | Activates or schedules a paid plan |
| `app/services/company_subscriptions/auto_balance_service.rb` | Expires a plan term, forfeits remainder, activates next grant |
| `app/services/company_subscriptions/queue_service.rb` | Live queue tail / next start |
| `app/services/company_credit_deduction/base_service.rb` | Deduction core (plan → promo → main, negative allowed + metering) |
| `app/services/order_processing_v1/*` | POS pipeline services (checkout → pay → finalize) |
| `app/services/payments/*` | `InitiateService` + gateway strategies |
| `app/models/concerns/resource_usage_chargeable.rb` + `app/services/company_credit_deduction/resource_*` | Resource Usage pending charge + settlement |
| `app/jobs/company_resource_usage_settlement_job.rb` | 5-minute pending → wallet settlement sweep |
| `app/controllers/webhooks/payments/*` | Mock gateway webhooks (dual lookup: CompanyTransaction then Transaction) |
| `app/controllers/companies/top_ups_controller.rb` | Top-up page + gateway initiation |
| `app/jobs/company_usage_sync_job.rb` | Drains Kredis usage delta → Daily/Monthly usage tables |
| `app/jobs/company_subscriptions/auto_balance_job.rb` | 5-minute plan boundary sweep |
| `docs/DISCOUNTS.md` | Single-use discount engine — reserve at pay, consume on invoice paid (the only sanctioned Invoice-level money callback besides the derivation) |
| `config/initializers/constants.rb` | `CREDIT_RATES`, `RESOURCE_USAGE_RATES`, `RESOURCE_USAGE_SETTLEMENT_*`, `COMPANY_SUBSCRIPTION_PLANS`, `GATEWAY_STRATEGIES`, `GATEWAY_STRATEGY_CLASSES` |

---

## 13. Payment Gateway Architecture

### Core Principle

The payment process does one thing: **move a transaction from `pending` to `completed` (or `failed`).**

There is no payment logic in controllers, models, or jobs. Every gateway strategy is a self-contained service class that follows the same contract.

### Architecture

```
CompanyTransaction / Transaction
       │
       ▼
Payments::InitiateService
       │
       ├── Reads payment_method.strategy
       ├── Resolves class via GATEWAY_STRATEGY_CLASSES
       └── Instantiates and calls the gateway class
               │
               ▼
         Gateway Service (e.g., Payments::MockQrGateway)
               │
               ├── Builds API request
               ├── Calls external gateway (or returns immediately for system payments)
               └── Returns { success:, gateway_reference:, gateway_payload: }
```

### The Contract

Every gateway service class must:

1. Accept keyword arguments via `**kwargs` (splat) — each gateway receives all common params but only uses what it needs
2. Implement `#call` returning:
   - `{ success: true, gateway_reference: "...", gateway_payload: { ... } }` on success
   - `{ success: false, error: "..." }` on failure

### Adding a New Gateway

Three steps — no changes to InitiateService or controllers.

**1. Create the service class:**

```ruby
# app/services/payments/my_gateway.rb
module Payments
  class MyGateway
    def initialize(amount_cents:, invoice_id:, memo:, gateway_url:, secret_key:, **_args)
      @amount_cents = amount_cents
      @invoice_id = invoice_id
      @memo = memo
      @gateway_url = gateway_url
      @secret_key = secret_key
    end

    def call
      response = call_external_api(...)

      if response.success?
        { success: true, gateway_reference: response.txn_id, gateway_payload: response.body }
      else
        { success: false, error: response.error }
      end
    end
  end
end
```

**2. Register the strategy:**

```ruby
# config/initializers/constants.rb

GATEWAY_STRATEGIES = {
  # ...
  my_gateway: 14   # next available number >= 10
}.freeze

GATEWAY_STRATEGY_CLASSES = {
  # ...
  my_gateway: "Payments::MyGateway"
}.freeze
```

**3. Create a `PaymentMethod` / `CompanyPaymentMethod` record** with the new strategy.

Only strategies present in `GATEWAY_STRATEGY_CLASSES` receive company appointments at signup (`PaymentMethod#implemented_strategy?`). Registering the class is the switch that makes the gateway appear for new companies — it starts `inactive` until merchant credentials are configured. Mock strategies are `GATEWAY_STRATEGIES` enum keys only in development/test, so production companies start with Cash alone.

### Strategy Types

| Type | Value Range | Behavior | Examples |
|------|-------------|----------|---------|
| **System payments** | < 10 | Return success immediately — no external call | `Payments::Cash`, `Payments::WalletAutoDebit` |
| **External gateways** | >= 10 | Call external API, return result | `Payments::MockQrGateway`, `Payments::MockRedirectGateway` |

---

*End of document*
