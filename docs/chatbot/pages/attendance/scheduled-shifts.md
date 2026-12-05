---
id: attendance-scheduled-shifts
title: Shifts
kind: sidebar
group: Attendance
sidebar_item: Shifts
mobile: web-only
audience: [employee]
permissions: permission-based
depth: quick
related: [attendance-shift-templates, attendance-days, organization-employees, organization-branches]
last_verified: 2026-12-05
---

# Shifts

## What is this page for?

A shift assigns one employee to a working period on a date. Shifts are what the team is
expected to work; attendance compares the actual check-in and check-out against them.

## Where do I find it?

Open **Attendance** → **Shifts** in the sidebar.

The page is web-only. It is available to anyone whose role includes reading shifts; creating
and editing need the matching permissions.

## What do I see?

A filter bar with a date range and an **All** status select.

Below it, a table with **Employee**, **Date**, **Shift**, **Status**, and **Actions**.

The detail page shows the employee, the branch, the work date, the expected start and end,
and the status, with **Edit Scheduled Shift**.

## Buttons and destinations

| Control | Exact label | What it does | Destination |
|---|---|---|---|
| Add shift | **Add Shift** | Opens the form for a new shift | Opens a separate form page |
| Row name | the shift | Opens the shift detail page | Opens the shift detail page |
| Edit | pencil icon or **Edit Scheduled Shift** | Opens the form | Opens a separate edit page |
| Save new shift | **Save Shift** | Creates the shift | Returns to the detail page with a message |
| Save changes | **Save Changes** | Saves the shift | Returns to the detail page with a message |
| Cancel | **Cancel** | Leaves without saving | Returns to the previous page |
| Back | **Back** | Returns to the list | Opens the Shifts list |

## Rules and consequences

- A shift needs an employee, a branch, a work date, and an expected start and end.
- Choosing a **shift template** fills the expected start and end from it; you can still adjust
  them.
- The status tracks the shift through its life (scheduled, then completed or missed).
- The branch decides which attendance config applies (radius, Wi-Fi, photo).
- A shift for the same employee at overlapping times is a scheduling conflict; the attendance
  day shows the mismatch.
- Shifts cannot be deleted from this page.

## If something goes wrong

**The expected times are wrong.**
Edit the shift. Changing the template on the form refills the times.

**An employee cannot check in.**
Check the branch attendance config: location, Wi-Fi, and photo requirements must match.

**A shift is missing for a date.**
The list is filtered by date range. Widen the range or check the employee's schedule.

**“Scheduled shift not found.”** or **“Failed to load scheduled shifts.”**
The page did not load, or the shift was removed. Reload and try again.

## Why can't I see it?

The page needs permission to read scheduled shifts. If the item is missing from your sidebar,
your role does not include it. Ask the company owner to check your role on the Permissions
page.

## Mobile

Employees see their own shifts in the mobile app. Creating and editing shifts is web-only.

## Related pages

- [Shift Templates](shift-templates.md) — the patterns shifts copy.
- [Attendance Days](attendance-days.md) — the actual attendance result.
- [Employees](../organization/employees.md) — who is scheduled.
- [Branches](../organization/branches.md) — the location of the shift.

## Not available yet

- Recurring shifts or rotating rosters.
- Copying a week of shifts.
- Approving swaps between employees.
