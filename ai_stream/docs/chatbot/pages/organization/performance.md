---
id: organization-performance
title: Performance
kind: sidebar
group: Organization
sidebar_item: Performance
mobile: web-only
audience: [employee]
permissions: permission-based
depth: quick
related: [organization-employees, authorization-permissions]
last_verified: 2026-12-05
---

# Performance

## What is this page for?

Performance scores employees against the company's KPIs for a chosen period. It
combines each employee's measured values, the targets, and the weights into one
composite score, and shows how much paid revenue could not be attributed to an
employee.

The numbers are calculated when you open the page or change the period, so they reflect
the moment you asked.

## Where do I find it?

Open **Organization** → **Performance** in the sidebar.

The page is web-only. It is available to anyone whose role includes reading KPI
configuration.

## What do I see?

A period bar with a **Period** selector — This month, Last month, This quarter, Last
quarter, This year, or Custom — plus **From** and **To** date fields and an **Apply**
button. Choosing a preset refreshes immediately; **Custom** waits for **Apply**.

Three summary cards:

- **Employees scored** — how many employees have at least one KPI result.
- **Unattributed orders** — paid orders with no employee attached.
- **Unattributed revenue** — the money from those orders.

A note explains that some paid orders have no employee and their revenue is excluded
from employee scores.

Below the cards, a table with **Employee**, **Metrics**, and **Composite score**. Each
row opens that employee's scorecard.

If no KPI exists yet, the page shows “No KPI configured yet.” with a short explanation
and an **Add KPI** button.

The scorecard page shows the employee's composite score and a table with **KPI**,
**Actual**, **Target**, **Achievement**, and **Weight**, for the same period.

## Buttons and destinations

| Control | Exact label | What it does | Destination |
|---|---|---|---|
| Page help | info icon | Opens the help panel for this page | Opens a panel; no page change |
| Choose period | **Period** selector | Switches between the preset periods | Refreshes the page with that period |
| Set a range | **From** and **To** | Sets a custom date range | Used when **Apply** is pressed |
| Apply range | **Apply** | Recalculates for the custom range | Refreshes the page in place |
| KPI settings | **KPI Settings** | Opens the screen where KPIs, targets, and weights are configured | Opens the KPI Settings page |
| Add first KPI | **Add KPI** | Opens the same KPI Settings screen | Opens the KPI Settings page |
| Open scorecard | employee row | Opens that employee's KPI breakdown | Opens the scorecard page |
| Back from scorecard | **Performance** breadcrumb | Returns to the leaderboard | Opens Performance |

## Rules and consequences

- Scores are calculated for the selected period only. Changing the period changes every
  number on the page.
- A custom range needs both dates. With only one, the page shows “Choose both dates.”
  and does not recalculate.
- The period is kept in the address bar, so a reload or a shared link opens the same
  range.
- Only paid orders count toward revenue KPIs, and only when an employee is attached.
  Unattributed revenue is shown separately so the gap is visible.
- An employee with no applicable KPI is left out of the leaderboard rather than scored
  as zero.
- This screen only reads. Creating KPIs, targets, and weights happens in KPI Settings.

## If something goes wrong

**“Choose both dates.”**
You picked a custom range with one date missing. Fill in **From** and **To**, then press
**Apply**.

**“No KPI configured yet.”**
The company has no KPI. Open **KPI Settings** (or **Add KPI**) and create the first one.

**“No KPI applies to this employee yet.”**
The employee's role, category, or branch does not match any KPI for this period. Check
the KPI conditions in KPI Settings.

**“Employee not found.”**
The employee was removed, or the scorecard link is stale. Go back to **Performance** and
open the row again.

**“Failed to load performance.”**
The page did not calculate. Reload it and try a different period. If it keeps failing,
open **System** → **Help Center**.

**A number looks wrong.**
Scores are calculated on demand. Check the source orders and the KPI settings, then
reload the page before treating it as a reporting problem.

## Why can't I see it?

The page needs permission to read KPI configuration. If the item is missing from your
sidebar, your role does not include it. The **KPI Settings** button only appears when
you are allowed to manage KPIs; without it, the page is read-only. Ask the company owner
to check your role on the Permissions page.

## Mobile

Performance is not part of the mobile app. Open the product in a desktop browser.

## Related pages

- [Employees](employees.md) — the people being scored.
- [Permissions](../authorization/permissions.md) — where the read and manage access is
  granted.

## Not available yet

- Editing a KPI, target, or weight from this page.
- Exporting the leaderboard or a scorecard.
- Choosing the period from the mobile app.
