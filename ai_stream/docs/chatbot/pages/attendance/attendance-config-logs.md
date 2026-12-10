---
id: attendance-config-logs
title: Attendance Config Logs
kind: sidebar
group: Attendance
sidebar_item: Attendance Config Logs
mobile: web-only
audience: [employee]
permissions: permission-based
depth: quick
related: [attendance-configs, attendance-days, authorization-permission-logs]
last_verified: 2026-12-05
---

# Attendance Config Logs

## What is this page for?

This is the audit trail for attendance configuration changes. Every save on **Attendance
Configs** writes a row with who changed it, when, which config, and what changed — so a change
that blocked or allowed a check-in can be traced.

## Where do I find it?

Open **Attendance** → **Attendance Config Logs** in the sidebar.

The page is web-only. It is available to anyone whose role includes reading attendance config
logs.

## What do I see?

A filter bar with **Config**, **Branch**, **Action**, and **Changed By** selects, each
starting with “All”, plus a search.

Below it, a table with **When**, **Name**, **Branch**, **Action**, **Changed By**, and
**Actions**.

The entry page shows the change and the configuration as it was saved.

## Buttons and destinations

| Control | Exact label | What it does | Destination |
|---|---|---|---|
| Filter | the four selects and search | Narrows the log | Updates the list |
| Open entry | eye icon | Opens the change | Opens the entry page |
| Back | **Back** | Returns to the log | Opens Attendance Config Logs |
| Page controls | page numbers and arrows | Moves through older entries | Opens that page |

## Rules and consequences

- The log is append-only. Entries are written when a config is saved.
- The entry keeps the values from that moment, so later changes do not rewrite history.
- Filters combine: config, branch, action, and changed-by all apply together.
- The log does not restore a previous configuration. Use it as a reference and reapply the
  settings in **Attendance Configs**.

## If something goes wrong

**“Failed to load attendance config logs.”**
The list did not load. Reload the page. If it keeps failing, open **System** → **Help
Center**.

**“Failed to load attendance config log.”**
The entry did not load. Go back to the list and open it again.

**The list is empty after filtering.**
The filters are still applied. Set every select to “All”, clear the search, and try again.

**A change is missing.**
Only saved changes are logged. Editing a config without pressing Save writes nothing.

## Why can't I see it?

The page needs permission to read attendance config logs. If the item is missing from your
sidebar, your role does not include it. Ask the company owner to check your role on the
Permissions page.

## Mobile

Attendance Config Logs is not part of the mobile app. Open the product in a desktop browser.

## Related pages

- [Attendance Configs](attendance-configs.md) — where the changes are made.
- [Attendance Days](attendance-days.md) — the check-ins the config affects.
- [Permission Logs](../authorization/permission-logs.md) — the same idea for access.

## Not available yet

- Restoring a config from a log entry.
- Exporting the log.
- Editing or deleting entries.
