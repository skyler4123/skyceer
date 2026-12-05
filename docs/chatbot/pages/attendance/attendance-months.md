---
id: attendance-months
title: Attendance Months
kind: sidebar
group: Attendance
sidebar_item: Attendance Months
mobile: web-only
audience: [employee]
permissions: permission-based
depth: quick
related: [attendance-days, attendance-requests, payroll-data]
last_verified: 2026-12-05
---

# Attendance Months

## What is this page for?

An attendance month rolls the daily attendance into a monthly summary per employee: days
present, days absent, hours, and the daily breakdown. Payroll reads this summary.

**Collect Data** recalculates the month from the attendance days and requests.

## Where do I find it?

Open **Attendance** → **Attendance Months** in the sidebar.

The page is web-only. It is available to anyone whose role includes reading attendance months.

## What do I see?

A list of months with a **Collect Data** action.

The month detail shows, per employee:

- **Days Present** and **Days Absent**,
- worked hours and the daily breakdown,
- each day with **Check In**, **Check Out**, and **Attendance Status**.

## Buttons and destinations

| Control | Exact label | What it does | Destination |
|---|---|---|---|
| Collect | **Collect Data** | Recalculates the month from days and requests | Posts the action and refreshes |
| Open month | the month | Opens the monthly summary | Opens the month detail |
| Back | **Back** | Returns to the list | Opens Attendance Months |
| Page controls | page numbers and arrows | Moves through months | Opens that month |

## Rules and consequences

- **Collect Data** is what makes a month current. A check-in or an approved request does not
  update the month until it is collected.
- Collection reads attendance days, approved requests, and the shift schedule.
- Re-collecting a month replaces its totals with the latest data. It does not delete the
  underlying days.
- Payroll uses the collected month. Collect before running payroll.
- Absent days with no approved request count as absent.

## If something goes wrong

**The month is out of date.**
Press **Collect Data** and reopen the month.

**An approved request is not reflected.**
Collect the month again; the request updates the day, and collection rolls the day up.

**The totals do not match the daily rows.**
Re-collect. If the mismatch remains, open **System** → **Help Center** with the month and
employee.

**“Attendance data collected” is not shown.**
The collection did not run. Reload and try again.

## Why can't I see it?

The page needs permission to read attendance months. If the item is missing from your sidebar,
your role does not include it. Ask the company owner to check your role on the Permissions
page.

## Mobile

Employees see their own month from the mobile **Attendance** tab. Collecting is web-only.

## Related pages

- [Attendance Days](attendance-days.md) — the daily rows the month rolls up.
- [Attendance Requests](attendance-requests.md) — the corrections collection applies.
- **Payroll** → **Payroll Data** — where the month is paid.

## Not available yet

- Locking a month after payroll.
- Adjusting a monthly total by hand.
- Exporting the month.
