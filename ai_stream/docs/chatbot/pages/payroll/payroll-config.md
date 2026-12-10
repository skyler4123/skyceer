---
id: payroll-config
title: Payroll Config
kind: sidebar
group: Payroll
sidebar_item: Payroll Config
mobile: web-only
audience: [employee]
permissions: permission-based
depth: quick
related: [payroll-data, attendance-months, organization-employees]
last_verified: 2026-12-05
---

# Payroll Config

## What is this page for?

Payroll Config decides what a payroll generation reads and who it includes: which attendance
source counts, which statuses are skipped, and which business types, branches, and employees
are paid.

## Where do I find it?

Open **Payroll** → **Payroll Config** in the sidebar.

The page is web-only. It needs permission to read payroll; saving needs update.

## What do I see?

A settings form with:

- **Date Basis** — which date the period uses.
- **Include attendance months** and **Include attendance days** — the sources generation sums.
- **Excluded lifecycle statuses** and **Excluded workflow statuses** — records skipped.
- **Business types**, **Branch IDs**, and **Employee IDs** — the people included.

## Buttons and destinations

| Control | Exact label | What it does | Destination |
|---|---|---|---|
| Save | **Save Config** | Saves every setting on the page | Returns with “Payroll config updated” |
| Cancel | **Cancel** | Leaves without saving | Returns to the previous page |

## Rules and consequences

- Include at least one attendance source. With both off, generation has nothing to sum.
- Excluding a status removes its records from the calculation but does not delete them.
- Employee IDs, branch IDs, and business types narrow who is generated. An empty list means
  no filter for that field; making it too specific silently drops people.
- The configuration is company-wide.
- Changes apply to the **next** generation, not to rows already generated.

## If something goes wrong

**A generated payroll is missing an employee.**
Check the employee's business type, branch, and whether their ID is in the included list.

**A status should count but does not.**
Add it to the included set by removing it from the excluded statuses.

**The totals look low.**
Check that both attendance sources you expect are included, and that the attendance month was
collected.

**“Failed to update payroll config.”**
The save did not complete. Reload, re-enter the values, and save again.

**“Failed to load payroll config.”**
The page did not load. Reload it.

## Why can't I see it?

The page needs permission to read payroll. If the item is missing from your sidebar, your role
does not include it. Saving needs update permission. Ask the company owner to check your role
on the Permissions page.

## Mobile

Payroll Config is not part of the mobile app. Employees only see their own payroll, behind a
password.

## Related pages

- [Payroll Data](payroll-data.md) — where generation runs.
- [Attendance Months](../attendance/attendance-months.md) — the source totals.
- [Employees](../organization/employees.md) — the people included.

## Not available yet

- Picking branches or employees from a list; the fields take identifiers.
- Per-branch payroll rules.
- Previewing a generation before saving.
