---
id: attendance-logs
title: Attendance Logs
kind: sidebar
group: Attendance
sidebar_item: Attendance Logs
mobile: web-only
audience: [employee]
permissions: permission-based
depth: quick
related: [attendance-days, attendance-configs, organization-employees]
last_verified: 2026-12-05
---

# Attendance Logs

## What is this page for?

Attendance logs are the raw check-in and check-out events recorded by the mobile app: who
checked in, from which device, at which location, and when. They explain how an attendance day
got its result.

## Where do I find it?

Open **Attendance** → **Attendance Logs** in the sidebar.

The page is web-only and read-only. It is available to anyone whose role includes reading
attendance logs.

## What do I see?

A filter bar with an employee select, a **From** and **To** date, and a search.

Below it, a table with **Employee**, **Device**, **Location**, **From**, **To**, and
**Actions**.

The entry page shows the recorded device and location for the check-in or check-out.

## Buttons and destinations

| Control | Exact label | What it does | Destination |
|---|---|---|---|
| Open entry | eye icon | Opens the log entry | Opens the detail page |
| Filter | dates and employee | Narrows the list | Updates the list |
| Back | **Back** | Returns to the list | Opens Attendance Logs |
| Page controls | page numbers and arrows | Moves through older logs | Opens that page |

## Rules and consequences

- Logs are written by the mobile app; they cannot be created or edited by hand.
- A log records the device and the location the check-in came from, so a disputed check-in can
  be reviewed.
- Logs feed the attendance day. If a log exists but the day is absent, the day was not
  collected yet.
- Filtering by date uses the branch clock.
- Logs are kept for the audit trail and are not deleted from this page.

## If something goes wrong

**An employee says they checked in but the day is absent.**
Find the log first. If the log exists, collect the month in **Attendance Months**. If no log
exists, the check-in never reached the server — usually location permission or network.

**The location is wrong.**
The device reported that location. Check the branch config radius and map point.

**The device is unknown.**
A different phone or a browser was used. Devices are not registered; the value is recorded as
reported.

**“Failed to load attendance logs.”** or **“Failed to load attendance log.”**
The page did not load. Reload it.

## Why can't I see it?

The page needs permission to read attendance logs. If the item is missing from your sidebar,
your role does not include it. Ask the company owner to check your role on the Permissions
page.

## Mobile

The mobile app writes these logs when an employee checks in or out. Reviewing them is
web-only.

## Related pages

- [Attendance Days](attendance-days.md) — the result built from these logs.
- [Attendance Configs](attendance-configs.md) — the radius and Wi-Fi rules.
- [Employees](../organization/employees.md) — the people in the log.

## Not available yet

- Registering devices or blocking unknown ones.
- Exporting the logs.
- Manually adding a missed check-in.
