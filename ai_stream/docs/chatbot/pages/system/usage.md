---
id: system-usage
title: Usage
kind: sidebar
group: System
sidebar_item: Usage
mobile: web-only
audience: [employee]
permissions: permission-based
depth: quick
related: [system-top-up, system-billing, system-faq]
last_verified: 2026-12-21
---

# Usage

## What is this page for?

Usage shows how the company spends its credits: what is left, what was used today, the last
seven days, and settled resource charges in **Resource Logs**. Credits pay for created
records and stored files, so this page explains a balance that looks lower than expected.

## Where do I find it?

Open **System** → **Usage** in the sidebar.

The page is web-only. It needs permission to read the company wallet.

## What do I see?

- **Credits Remaining** — the balance, split into **Plan**, **Promo**, and **Main** when a
  plan is applied. Plan credits are spent first, then promotional, then purchased.
- **Plan Credits** — appears only when a subscription plan has been applied to the company;
  the tooltip shows the expiry.
- **Daily Usage** — credits used per day over the last seven days.
- Used today, including charges that are still settling.
- **Pending Credits** — credits queued since the last update (a few minutes ago). Included in
  Used Today; the amounts settle from your balances shortly after.
- Credits are charged when records are created (for example a branch, an employee, a
  customer, a product, a stock, service, facility, or event record). Viewing pages is free.
- **Resource Logs** — settled resource charges, newest first, always shown. Each settlement
  appears once with its total charge and the balance after it; open **Details** on the row to
  see the charge split by resource type. A settlement appears here every few minutes.
- **Storage Logs** — the daily storage count and credits charged for each scan
  (latest 30), always shown. The first 250 MB is free; a row noted
  “Suspended — not charged” was counted but not billed.

A **Refresh** action reloads the numbers.

## Buttons and destinations

| Control | Exact label | What it does | Destination |
|---|---|---|---|
| Refresh | **Refresh** | Reloads the balances and the logs | Updates the page in place |
| Details | **Details** | Expands a Resource Logs row to show its charge split by resource type | Shows the breakdown in place |

The page has no top-up action of its own. Credits are bought from **System** → **Top Up**.

## Rules and consequences

- Plan credits are always spent before promotional and purchased credits because they expire
  at the end of the plan term.
- Promotional credits are spent after plan credits and before purchased credits.
- Unused plan credits are not carried over when the plan term ends.
- Resource usage is recorded once per settled batch; Resource Logs show the batch total and
  the remaining balance, with the per-resource split under **Details**. There is no logging toggle.
- Until the first settlement, Resource Logs say “No resource charges yet”.
- The Pending Credits figure is a partial amount inside the daily figure, not an extra charge.
  Record-creation charges appear there right away and settle from the balances within a few
  minutes; the balances shown are the settled amounts, with pending charges reported apart.
- Balances are per company, not per employee.
- There is no self-serve way to buy a subscription plan yet.
- To stop a plan renewing, the company owner turns off auto-renewal on **System** → **Billing**.
  That stops the next term's credit grant only; the current plan stays active until its end
  date, and fees already paid are not refunded. A plan does not cover usage beyond the credits
  granted. Purchased top-up credits are not refundable either.

## If something goes wrong

**The balance dropped without a matching action.**
Check **Resource Logs** for the settled creation charges behind the drop. A daily storage
charge can also lower the balance — check **Storage Logs** on this page.

**The daily figure looks lower than expected.**
Charges settle a few minutes after a record is created. Wait a moment, then use **Refresh**
to reload the numbers.

**“Failed to load usage data.”**
The page did not load. Reload it. If it keeps failing, open **System** → **Help Center**.

**Credits ran out.**
Open **System** → **Top Up** to buy more, or **System** → **Billing** to review the history.

## Why can't I see it?

The page needs permission to read the company wallet. If the item is missing from your
sidebar, your role does not include it. Ask the company owner to check your role on the
Permissions page.

## Mobile

Usage is not part of the mobile app. Open the product in a desktop browser.

## Related pages

- [Top Up](top-up.md) — buying credits.
- [Billing](billing.md) — orders, transactions, and invoices.
- [FAQ](faq.md) — answers about credits.

## Not available yet

- Self-serve subscription plans; a plan can only be applied by our team for now.
- Back-filling a usage log.
- Exporting usage.
- A spend limit or alert threshold.
