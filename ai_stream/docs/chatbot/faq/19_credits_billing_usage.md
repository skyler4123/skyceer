---
id: faq-credits-billing-usage
title: Credits, billing & usage
kind: faq
source: In-app FAQ page
questions: 8
last_verified: '2026-12-21'
---

# Credits, billing & usage

## How does the app charge for usage?

The standard self-serve billing uses prepaid credits. A company wallet can hold three balances: plan credits from a subscription plan applied by our team, purchased credits from a top-up (main), and granted promotional credits (promo). Metered actions deduct after a successful request in this order: plan credits first, then promo, then main. There is no invoice-per-action; the wallet is the billing boundary, and Billing shows the purchase history behind the balance. A new company receives a promotional balance so it can start working immediately. Self-serve subscription plans are not available yet.

## Can I subscribe to a plan?

Not yet. Self-serve subscription plans are not available in the app. The app currently sells prepaid credits through Top Up. If a plan has been applied to your company, its plan credits appear on Usage and Billing, are used before promo and main because they expire, and unused plan credits expire at the end of the term. To ask whether a plan is available for your company, open Help Center.

**Where to go**

- Open **System** → **Help Center**.
- Open **System** → **Top Up**.

## What are plan, promo, and main credits?

Plan credits come from a subscription plan applied to your company. They are spent first because they expire at the end of the plan term; unused plan credits are not carried over. Promo credits are granted by the app, a signup bonus, or a promotional campaign and are spent after plan credits. Main credits are purchased through a top-up and are spent last. The three balances together decide whether the company is active or suspended. Self-serve plans are not available yet.

## Which actions consume credits, and when exactly?

Credits are charged when records are created, at the flat rates in the rate table: a branch costs 1,000 credits, an employee 100, and a customer, product, stock, service, facility, or event record 50 each. Viewing pages is free. A creation is charged only after it succeeds, the charge appears on the Usage page right away, and it is settled from your balances within a few minutes. Stored files are charged separately once a day for space above the free tier. A charge never blocks creating the record.

## What happens when the balance reaches zero or goes negative?

Deductions do not stop at zero; the wallet can go negative, and the total balance derives the company's status. At zero or below, the company is suspended: normal web, data, and mobile surfaces are blocked, while Top Up, Billing, Usage, and the FAQ remain available so the owner can recover. When a plan term ends, unused plan credits expire; the total of plan, promo, and main then decides the status. Topping up raises the balance and reactivates the company. There is no separate debt balance and no automatic credit card charge.

## How do I top up, and which payment options are available?

Open Top Up from the System group. The page shows the country-based credit tiers and the company payment options, then starts the selected gateway flow; a completed company order creates the invoice and transaction and credits the wallet. Cash and mock QR/redirect methods are set up for you, while external gateways stay inactive until merchant credentials are configured. The available tiers depend on the company's country, so the same money can buy a different credit amount in another market. Top Up sells prepaid credits only; it does not sell subscription plans yet.

**Where to go**

- Open **System** → **Top Up**.

## What do the Usage and Billing pages show?

Usage shows the wallet snapshot, the last seven daily totals, today's live counter, and the monthly total; its Resource Logs list the settled resource charges, newest first, with no toggle needed. Billing shows the wallet snapshot and the purchase history behind it: company orders, their invoices, and transactions. When a plan is active, both pages show plan credits and the plan expiry alongside promo and main credits. Both are read-only and stay available while the company is suspended, because they are how the owner understands and fixes the balance.

**Where to go**

- Open **System** → **Usage**.
- Open **System** → **Billing**.

## Are imports or background jobs charged?

No. Only a user action deducts credits for usage. Background processing, imports, order completion, demo data, and promo campaigns are free-credit. Those processes may still grant credits, such as a top-up completion or a promo campaign, and they may count usage, but they never charge usage. The one exception is the scheduled plan balance job: when a subscription term ends, it expires the unused plan credits (they are forfeited, not charged) and activates the next plan. It never records usage. This keeps a suspended company's background processing from digging a deeper negative balance.
