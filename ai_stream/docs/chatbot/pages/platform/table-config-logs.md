---
id: platform-table-config-logs
title: Table Config Logs
kind: sidebar
group: Platform
sidebar_item: Table Config Logs
mobile: web-only
audience: [employee]
permissions: permission-based
depth: quick
related: [platform-table-configs, platform-categories, authorization-permission-logs]
last_verified: 2026-12-05
---

# Table Config Logs

## What is this page for?

This is the audit trail for dynamic table changes. Every save on **Dynamic Tables** writes
a row here with who changed the config, which config it was, and a snapshot of the columns
at that moment.

## Where do I find it?

Open **Platform** → **Table Config Logs** in the sidebar.

The page is web-only. It is available to anyone whose role includes reading table config
logs.

## What do I see?

A filter bar with **Config**, **Category**, **Action**, and **Changed By** selects, each
starting with “All”, plus a search.

Below it, a table with **When**, **Name**, **Category**, **Action**, **Changed By**, and
**Actions**.

The entry page shows the change and a **Columns Snapshot** — the column layout as it stood
when the change was saved.

## Buttons and destinations

| Control | Exact label | What it does | Destination |
|---|---|---|---|
| Filter | the four selects and search | Narrows the log | Updates the list |
| Open entry | eye icon | Opens the snapshot | Opens the entry page |
| Back | **Back** | Returns to the log | Opens Table Config Logs |
| Page controls | page numbers and arrows | Moves through older entries | Opens that page |

## Rules and consequences

- The log is append-only. Entries are written when a table config is saved.
- The **Columns Snapshot** preserves the layout at that moment, so later changes do not
  rewrite history.
- Filters combine: config, category, action, and changed-by all apply together.
- The log does not restore a previous layout. Use the snapshot as a reference and reapply
  the columns in **Dynamic Tables**.

## If something goes wrong

**“Failed to load table config logs.”**
The list did not load. Reload the page. If it keeps failing, open **System** → **Help
Center**.

**“Failed to load table config log.”**
The entry did not load. Go back to the list and open it again.

**The list is empty after filtering.**
The filters are still applied. Set every select to “All”, clear the search, and try again.

**A change is missing.**
Only saved changes are logged. Editing a config without pressing Save writes nothing.

## Why can't I see it?

The page needs permission to read table config logs. If the item is missing from your
sidebar, your role does not include it. Ask the company owner to check your role on the
Permissions page.

## Mobile

Table Config Logs is not part of the mobile app. Open the product in a desktop browser.

## Related pages

- [Dynamic Tables](table-configs.md) — where the changes are made.
- [Categories](categories.md) — the category a config belongs to.
- [Permission Logs](../authorization/permission-logs.md) — the same idea for access.

## Not available yet

- Restoring a layout from a snapshot.
- Exporting the log.
- Editing or deleting entries.
