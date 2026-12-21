---
id: general-dashboard
title: Dashboard
kind: sidebar
group: General
sidebar_item: Dashboard
mobile: web-only
audience: [employee]
permissions: permission-based
depth: quick
related: [settings-dashboard-config, general-analytics, sales-orders]
last_verified: 2026-12-21
---

# Dashboard

## What is this page for?

The dashboard is the company's daily overview: key metrics, revenue and orders, what needs
attention, recent sales, top customers, and the people working today. It is the page most
employees open first.

## Where do I find it?

Open **General** → **Dashboard** in the sidebar.

The page is web-only. Every signed-in employee can open it.

## What do I see?

A header with the page title, a **This month** label, a **Config** button, and — for roles
that can see financials — an **Analytics** button.

Below the header, a set of blocks. The company chooses which appear:

- Company details
- Key metrics
- Revenue & orders
- Sales channels
- Needs attention
- Recent orders
- Top customers
- Staff today
- Upcoming events
- Company wallet

Blocks are stacked full-width. A block that is switched off in the configuration is hidden
here, with its settings kept.

The **Company wallet** block shows the total credits, split into **Plan**, **Promo**, and
**Main**. The **Plan** figure appears only when a subscription plan has been applied and has
credits; plan credits expire when the plan term ends. There is no self-serve way to buy a
plan yet.

## Buttons and destinations

| Control | Exact label | What it does | Destination |
|---|---|---|---|
| Page help | info icon | Opens the help panel for this page | Opens a panel; no page change |
| Config | **Config** | Opens the block configuration | Opens **Settings** → **Dashboard Config** |
| Analytics | **Analytics** | Opens the financial analytics page | Opens **General** → **Analytics** |
| Top up | **Top up** | Opens the prepaid credit purchase page | Opens **System** → **Top Up** |
| Open a record | a row in a block | Opens the record it belongs to | Opens that record's page |

## Rules and consequences

- The dashboard is company-wide. Every employee sees the same blocks.
- Dashboard data is cached for a short time, so a sale or stock change can take a few
  minutes to appear. Reload the page if you need the newest number.
- The **Analytics** button only appears when your role can read invoices.
- **This month** is a fixed label on the header; the dashboard does not have a period
  selector. Use **Analytics** for other periods.
- Hiding a block is a company setting, not a personal one.
- Plan credits are spent before promo and main; unused plan credits expire at the end of the
  plan term.
- Viewing the dashboard is free; credits are used when records are created (for example a
  branch, an employee, or a customer) and for daily storage above the free tier.

## If something goes wrong

**A block is missing.**
Open **Config** and check that its box is ticked, then save. Only the company owner can
save the layout.

**A number looks stale.**
Dashboard numbers are cached briefly. Wait a few minutes or reload the page before treating
it as a bug.

**The Analytics button is missing.**
Your role cannot read invoices. Ask the company owner to check your role.

**“What needs attention” lists an item you did not expect.**
It collects overdue or low-stock items across the company. Open the linked record to see
the detail.

## Why can't I see it?

The page is available to every employee. If the item is missing from your sidebar, the
company's sidebar arrangement hides it; open the dashboard from the home link or ask the
company owner.

## Mobile

The dashboard is not part of the mobile app. The mobile **Home** tab shows a different,
employee-focused summary.

## Related pages

- [Dashboard Config](../settings/dashboard-config.md) — which blocks appear.
- [Analytics](analytics.md) — the financial view with periods.
- [Orders](../sales/orders.md) — the records behind recent sales.

## Not available yet

- Self-serve subscription plans; a plan can only be applied by our team for now.
- Choosing a period on the dashboard.
- A personal layout per employee.
- Exporting the dashboard.
