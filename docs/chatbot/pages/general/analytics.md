---
id: general-analytics
title: Analytics
kind: sidebar
group: General
sidebar_item: Analytics
mobile: web-only
audience: [employee]
permissions: permission-based
depth: quick
related: [general-dashboard, settings-analytics-config, sales-invoices, organization-performance]
last_verified: 2026-12-05
---

# Analytics

## What is this page for?

Analytics turns sales, cost, customers, stock, and workforce data into a financial view of
the company. It answers questions the dashboard cannot: margins, revenue mix, cohort
behaviour, inventory velocity, and customer lifetime value, for a chosen period.

## Where do I find it?

Open **General** → **Analytics** in the sidebar.

The page is web-only and needs permission to read invoices, because it exposes money.

## What do I see?

A period selector with **This month**, **Last month**, **Last 6 months**, and **This year**,
a **Config** button, and a set of blocks the company chooses:

- Key pillars
- Secondary metrics
- Revenue vs tracked cost
- Revenue mix
- Top products & services
- Customer cohorts
- Inventory velocity
- Workforce
- Top customers by lifetime value

Blocks are stacked full-width. A block switched off in the configuration is hidden, with its
settings kept.

## Buttons and destinations

| Control | Exact label | What it does | Destination |
|---|---|---|---|
| Period | **This month / Last month / Last 6 months / This year** | Recalculates the page for that period | Reloads the data in place |
| Config | **Config** | Opens the block configuration | Opens **Settings** → **Analytics Config** |
| Open a record | a row in a block | Opens the product, customer, or order | Opens that record's page |

## Rules and consequences

- The page needs invoice visibility. Without it the item is not available.
- The period applies to every block. Changing it recalculates the whole page.
- Analytics is calculated when the page opens or the period changes, so it reflects the moment
  of the request rather than a nightly snapshot.
- **Top customers by lifetime value** is all-time, not limited to the selected period.
- Revenue is based on paid orders only. Unattributed orders are shown separately on
  **Performance**, not folded into employee figures.
- Block order and visibility are company-wide settings, not personal.

## If something goes wrong

**A block is missing.**
Open **Config** and check that its box is ticked, then save. Only the company owner can save
the layout.

**A number differs from the dashboard.**
The dashboard is cached briefly and uses its own period label; analytics recalculates on
demand. Compare the periods before treating it as a bug.

**A number looks wrong.**
Check the source records first — orders, invoices, stock — then reload the page. If it still
looks wrong, open **System** → **Help Center** with the period and the block name.

**“Failed to load analytics.”**
The page did not calculate. Reload and try a different period.

## Why can't I see it?

The page needs permission to read invoices. If the item is missing from your sidebar, your
role does not include invoices. Ask the company owner to check your role on the Permissions
page.

## Mobile

Analytics is not part of the mobile app. Open the product in a desktop browser.

## Related pages

- [Analytics Config](../settings/analytics-config.md) — which blocks appear.
- [Dashboard](dashboard.md) — the daily overview.
- [Invoices](../sales/invoices.md) — the records behind revenue.
- [Performance](../organization/performance.md) — employee KPI scores.

## Not available yet

- Exporting the analytics page.
- Choosing a custom date range.
- Comparing two periods side by side.
