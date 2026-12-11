---
id: payroll-data
title: Payroll Data
kind: sidebar
group: Payroll
sidebar_item: Payroll Data
mobile: web-only
audience: [employee]
permissions: permission-based
depth: quick
related: [payroll-config, attendance-months, organization-employees]
last_verified: 2026-12-10
---

# Payroll Data

## What is this page for?

Payroll Data turns attendance into pay. Each row is one employee for one month: worked
minutes, the calculated pay, and the payroll status. **Generate** rebuilds the month from the
collected attendance using the payroll configuration.

## Where do I find it?

Open **Payroll** → **Payroll Data** in the sidebar.

The page is web-only. It needs permission to read payroll.

## What do I see?

A summary for the selected month and a table with **Employee**, **Month**, **Status**, **Work
Minutes**, and **Net Pay**. A notice at the top reminds that payroll amounts are sensitive
personal data and only people with payroll permission should open the page.

When the month has no rows, the table says “No payroll data for this month.”

## Buttons and destinations

| Control | Exact label | What it does | Destination |
|---|---|---|---|
| Generate | **Generate** | Rebuilds the month's payroll rows from attendance | Posts the action and refreshes |
| Open row | the employee row | Opens that payroll row | Opens the payroll detail |
| Back | **Back** | Returns to the list | Opens Payroll Data |

## Rules and consequences

- **Generate** reads collected attendance. Collect the month in **Attendance Months** first;
  otherwise payroll uses stale totals.
- Generation replaces the month's rows with fresh calculations. Manual edits to the month are
  lost.
- Work minutes and net pay come from the payroll configuration: which sources count, which
  statuses are excluded, and which branches and employees are included.
- A row's status tracks whether it has been generated and paid.
- Payroll is per company. The mobile app shows an employee their own payroll behind a password.

## If something goes wrong

**The month is empty.**
Collect the attendance month, then generate payroll.

**An employee is missing.**
Check the payroll configuration's employee, branch, and business-type filters. An excluded
employee is not generated.

**A value looks like last month.**
The attendance month was not collected before generation. Collect and generate again.

**“Payroll generated” is not shown.**
The generation did not run. Check the permission and try again.

**“Failed to generate payroll.”**
The run failed. The previous rows remain. Open **System** → **Help Center** if it repeats.

## Why can't I see it?

The page needs permission to read payroll. If the item is missing from your sidebar, your role
does not include it. Ask the company owner to check your role on the Permissions page.

## Mobile

Employees open their own payroll from the mobile **Profile** tab behind a password. Generating
payroll is web-only.

## Related pages

- [Payroll Config](payroll-config.md) — what generation reads and excludes.
- [Attendance Months](../attendance/attendance-months.md) — the source totals.
- [Employees](../organization/employees.md) — who is paid.

## Not available yet

- Editing an individual payroll row.
- Approving a payroll run as a batch.
- Exporting payroll.
