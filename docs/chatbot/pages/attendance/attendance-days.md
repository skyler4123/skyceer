---
id: attendance-days
title: Attendance Days
kind: sidebar
group: Attendance
sidebar_item: Attendance Days
mobile: web-only
audience: [employee]
permissions: permission-based
depth: quick
related: [attendance-scheduled-shifts, attendance-requests, attendance-logs, organization-employees]
last_verified: 2026-12-05
---

# Attendance Days

## What is this page for?

Attendance days are the daily result for each employee: when they checked in, when they
checked out, and whether the day counts as present, late, absent, or on leave. Monthly payroll
and the attendance month summary are built from these rows.

## Where do I find it?

Open **Attendance** → **Attendance Days** in the sidebar.

The page is web-only and read-only. It is available to anyone whose role includes reading
attendance days.

## What do I see?

A filter bar with an **All** status select, a date range, and a search.

Below it, a table with **Employee**, **Date**, **Check In**, **Check Out**, **Attendance
Status**, and **Actions**.

The detail page shows the same values with the shift it belongs to and any related request.

## Buttons and destinations

| Control | Exact label | What it does | Destination |
|---|---|---|---|
| Open day | eye icon | Opens the attendance day | Opens the detail page |
| Filter | status select | Shows present, late, absent, or leave rows | Updates the list |
| Back | **Back** | Returns to the list | Opens Attendance Days |
| Page controls | page numbers and arrows | Moves through older days | Opens that page |

There are no buttons here that change attendance.

## Rules and consequences

- Attendance days are produced by check-in and check-out, not edited by hand.
- A day with no check-in and no approved request counts as absent.
- A check-in after the shift's grace period counts as late.
- An approved attendance request corrects the day; a rejected one leaves it unchanged.
- Check-in and check-out times use the branch clock.
- The list is read-only; corrections go through **Attendance Requests**.

## If something goes wrong

**An employee is marked absent.**
Check whether they checked in and whether a request was approved. If the check-in exists but
the day is absent, open **Attendance** → **Attendance Logs**.

**A day shows the wrong time.**
Times follow the branch clock. Compare the check-in with the branch timezone.

**A request was approved but the day did not change.**
The day may need to be collected again in **Attendance Months**.

**“Failed to load attendance record.”** or **“Failed to load attendance days.”**
The page did not load. Reload it.

## Why can't I see it?

The page needs permission to read attendance days. If the item is missing from your sidebar,
your role does not include it. Ask the company owner to check your role on the Permissions
page.

## Mobile

Employees check in and out from the mobile **Attendance** tab. The day list is web-only.

## Related pages

- [Shifts](scheduled-shifts.md) — the expected hours.
- [Attendance Requests](attendance-requests.md) — how a day is corrected.
- [Attendance Logs](attendance-logs.md) — the raw check-in events.
- [Employees](../organization/employees.md) — the people in the list.

## Not available yet

- Editing a day directly.
- Manual attendance entry for a forgotten check-out.
- Exporting the day list.
