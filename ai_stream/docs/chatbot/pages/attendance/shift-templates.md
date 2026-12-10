---
id: attendance-shift-templates
title: Shift Templates
kind: sidebar
group: Attendance
sidebar_item: Shift Templates
mobile: web-only
audience: [employee]
permissions: permission-based
depth: quick
related: [attendance-scheduled-shifts, attendance-days, organization-employees]
last_verified: 2026-12-05
---

# Shift Templates

## What is this page for?

A shift template is a reusable working pattern: a name, a start and end time, an unpaid
break, and a grace period. Shifts are created from templates, so the same morning or night
pattern is defined once.

## Where do I find it?

Open **Attendance** → **Shift Templates** in the sidebar.

The page is web-only. It is available to anyone whose role includes reading shift templates;
creating and editing need the matching permissions.

## What do I see?

A table of templates with their name, **Start Time**, **End Time**, **Break**, **Grace**, and
**Actions**.

The detail page shows the same values plus the description, with **Edit Shift Template**.

## Buttons and destinations

| Control | Exact label | What it does | Destination |
|---|---|---|---|
| Add template | **Add** | Opens the form for a new template | Opens a separate form page |
| Row name | the template name | Opens the detail page | Opens the template detail page |
| Edit | pencil icon or **Edit Shift Template** | Opens the form | Opens a separate edit page |
| Save new template | **Save Shift Template** | Creates the template | Returns to the detail page with a message |
| Save changes | **Save Changes** | Saves the times and break | Returns to the detail page with a message |
| Cancel | **Cancel** | Leaves without saving | Returns to the previous page |
| Back | **Back** | Returns to the list | Opens the Shift Templates list |

## Rules and consequences

- A template needs a name, a start time, and an end time.
- The **unpaid break** is subtracted from worked time for payroll and attendance totals.
- The **grace period** is how late someone can check in before the shift counts as late.
- A template that crosses midnight is allowed; the end time belongs to the next day.
- Changes affect shifts created or updated afterwards. Existing scheduled shifts keep the
  times they were saved with.
- Templates cannot be deleted from this page.

## If something goes wrong

**A new shift has the wrong times.**
Check the template's start, end, and break. The shift copies the template when it is created.

**A check-in is marked late immediately.**
Raise the grace period if the team needs a buffer.

**“Failed to load shift templates.”** or **“Shift template not found.”**
The page did not load, or the template was removed. Reload and try again.

## Why can't I see it?

The page needs permission to read shift templates. If the item is missing from your sidebar,
your role does not include it. Ask the company owner to check your role on the Permissions
page.

## Mobile

Shift Templates is not part of the mobile app. Open the product in a desktop browser.

## Related pages

- [Shifts](scheduled-shifts.md) — the scheduled shifts created from templates.
- [Attendance Days](attendance-days.md) — the daily attendance result.
- [Employees](../organization/employees.md) — the people scheduled.

## Not available yet

- Deleting a template.
- Overnight rules beyond the next-day end time.
- Applying a template to many employees at once.
