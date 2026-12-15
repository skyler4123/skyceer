---
id: system-billing
title: Billing
kind: sidebar
group: System
sidebar_item: Billing
mobile: web-only
audience: [employee]
permissions: permission-based
depth: quick
related: [system-usage, system-top-up, system-faq]
last_verified: 2026-12-12
---

# Billing

## What is this page for?

Billing is the money history of the company account: the credit balance, credit orders,
transactions, and invoices. Use it when a top-up is questioned or an invoice is needed.

## Where do I find it?

Open **System** → **Billing** in the sidebar.

The page is web-only. It needs permission to read company orders.

## What do I see?

- **Credit Balance** — the total credits, split into **Plan**, **Promo**, and **Main**.
- **Plan** — appears when a subscription plan has been applied to the company; the
  card also shows the plan expiry. Plan credits are used first.
- **Order History** — credit orders with **Order**, **Type**, **Amount**, **Credits**,
  and their status. A plan order says **Plan**; a scheduled plan also shows its start
  date.
- **Transactions** — the movements that changed the balance.
- **Invoice** — the document for an order, or “No invoice” when none exists.

When nothing has been bought yet, the list says “No orders yet”.

## Buttons and destinations

The tables are read-only. The only action on the page is the owner's **Cancel
auto-renewal** button on the plan card; the ways out are the other System items.

| Control | Exact label | What it does | Destination |
|---|---|---|---|
| Navigation | **System** → **Top Up** (sidebar) | Opens the page where credits are bought | Opens **System** → **Top Up** |
| Navigation | **System** → **Usage** (sidebar) | Opens the spending breakdown | Opens **System** → **Usage** |
| Cancel auto-renewal | **Cancel auto-renewal** | Turns off automatic renewal of the next plan term for the company owner; the current plan stays active until it ends | Updates the page in place |

## Rules and consequences

- The balance is company-wide and matches the wallet shown on **Usage**.
- An order appears after a top-up is started; it completes when the payment succeeds.
- A plan order is **Plan** type. A plan that starts later shows **Starts** and does not
  add to the balance until its term begins.
- Plan credits are used before promo and main because they expire when the plan term
  ends. Unused plan credits are not carried over.
- Transactions record every balance movement, including promotional credits, plan
  credits, and spending.
- An invoice exists only for an order that produced one. Cash or free promotional credits do
  not create an invoice.
- Billing is read-only. Money is added from **Top Up**, and spent by using the product.
  There is no self-serve way to buy a subscription plan yet.
- Top-ups are one-time prepaid purchases and are not refundable. Where the app has applied a
  subscription plan, the company owner can turn off auto-renewal on this page; that stops the
  next term's credit grant only — the current plan stays active until it ends, and fees
  already paid are not refunded. A plan is a cheaper prepaid credit grant for a fixed term;
  it does not cover usage beyond the credits granted.

## If something goes wrong

**The balance is wrong.**
Compare **Usage** and Billing. Usage explains what was spent per action; Billing shows the
orders that added credits.

**A payment is missing.**
The order may still be pending at the gateway. Check the order status; if the money left the
bank, open **System** → **Help Center** with the order reference.

**“No invoice.”**
That order has no invoice. Invoices are produced for paid credit orders only.

**“No orders yet.”**
No top-up has been started for this company.

**“Failed to load billing data.”**
The page did not load. Reload it.

## Why can't I see it?

The page needs permission to read company orders. If the item is missing from your sidebar,
your role does not include it. Ask the company owner to check your role on the Permissions
page.

## Mobile

Billing is not part of the mobile app. Open the product in a desktop browser.

## Related pages

- [Usage](usage.md) — where credits are spent.
- [Top Up](top-up.md) — where credits are bought.
- [FAQ](faq.md) — answers about credits and invoicing.

## Not available yet

- Self-serve subscription plans; a plan can only be applied by our team for now.
- Downloading an invoice as a PDF.
- Billing contacts or a tax ID for invoices.
- Billing from the mobile app.
