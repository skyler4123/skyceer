---
id: faq-credits-billing-usage
title: Credits, billing & usage
kind: faq
source: In-app FAQ page
questions: 7
last_verified: '2026-12-09'
---

# Credits, billing & usage

## How does Skyceer charge for usage?

Skyceer uses prepaid credits, not subscription tiers. A company wallet holds a main balance of purchased credits and a promo balance of granted credits, and metered actions deduct from it after a successful request. There is no invoice-per-action; the wallet is the billing boundary, and Billing shows the purchase history behind the balance. A new company receives a promotional balance so it can start working immediately.

## What is the difference between main and promo credits?

Main credits are purchased through a top-up and land in the main balance. Promo credits are granted by Skyceer, a signup bonus, or a promotional campaign and land in the promo balance. Deductions spend the promo balance first, then the main balance, so granted credits are used before purchased ones. Both balances can go negative in total, and the sum decides whether the company is active or suspended.

## Which actions consume credits, and when exactly?

Skyceer enables metering only for specific actions, and Skyceer's rate table sets the cost. The action metered today is Dashboard access at two credits per successful data load; the rate table also defines costs for order creation and customer creation, but those charges are not active yet. A request is charged only after it succeeds, not for a failed request, and a response served from Skyceer's short-lived data cache still counts as an access. The charge never blocks the page response.

## What happens when the balance reaches zero or goes negative?

Deductions do not stop at zero; the wallet can go negative, and the total balance derives the company's status. At zero or below, the company is suspended: normal web, data, and mobile surfaces are blocked, while Top Up, Billing, Usage, and the FAQ remain available so the owner can recover. Topping up raises the balance and reactivates the company. There is no separate debt balance and no automatic credit card charge.

## How do I top up, and which payment options are available?

Open Top Up from the System group. The page shows the country-based credit tiers and the company payment options, then starts the selected gateway flow; a completed company order creates the invoice and transaction and credits the wallet. Cash and mock QR/redirect methods are set up for you, while external gateways stay inactive until merchant credentials are configured. The available tiers depend on the company's country, so the same money can buy a different credit amount in another market.

**Where to go**

- Open **System** → **Top Up**.

## What do the Usage and Billing pages show?

Usage shows the wallet snapshot, the last seven daily totals, today's live counter, and the monthly total; an optional short logging window lists the individual usage rows. Billing shows the wallet snapshot and the purchase history behind it: company orders, their invoices, and transactions. Both are read-only and stay available while the company is suspended, because they are how the owner understands and fixes the balance.

**Where to go**

- Open **System** → **Usage**.
- Open **System** → **Billing**.

## Are imports or background jobs charged?

No. Only a user action can deduct credits. Background processing, imports, order completion, demo data, and promo campaigns are free-credit. Those processes may still grant credits, such as a top-up completion or a promo campaign, and they may count usage, but they never move credits out. This keeps a suspended company's background processing from digging a deeper negative balance.
