---
id: platform-table-configs
title: Dynamic Tables
kind: sidebar
group: Platform
sidebar_item: Dynamic Tables
mobile: web-only
audience: [employee]
permissions: permission-based
depth: quick
related: [platform-categories, platform-property-mappings, platform-table-config-logs, concept-dynamic-specialization, task-create-a-specialized-kind]
last_verified: 2026-12-11
---

# Dynamic Tables

## What is this page for?

A dynamic table config decides which columns a list page shows and which filters it
offers. Each config belongs to a resource and a category, so a clothing shop and a clinic
can see different columns on the same screen.

## Where do I find it?

Open **Platform** → **Dynamic Tables** in the sidebar.

The page is web-only. It is available to anyone whose role includes reading table configs;
creating and editing need the matching create and update permissions.

## What do I see?

A table of configs with **Name**, **Category**, **Property Mapping**, **Description**, and
**Actions**, with an **All Categories** select and a search.

The detail page shows **Column Config** and explains that column labels come from the
property mapping. Each column has:

- a **Display Name**,
- a **Type**, which controls which search and filter options are available,
- **Visible** — whether the column appears in the live table,
- **Search** — whether it participates in keyword search,
- **Filter** — the index-page filter configured for that column.

## Buttons and destinations

| Control | Exact label | What it does | Destination |
|---|---|---|---|
| Add config | **Add** | Opens the form for a new config | Opens a separate form page |
| Row name | the config name | Opens the config detail page | Opens the config detail page |
| Add column | **Add Column** | Adds a column to the layout | Updates the editor in place |
| Add bucket | **Add Bucket** | Adds another filter bucket | Updates the editor in place |
| Save new config | **Save Table Config** | Creates the config | Returns to the detail page |
| Save changes | **Save Changes** | Applies the column and filter changes | Saves and returns |
| Back | **Back to Dynamic Tables** | Returns to the list | Opens the Dynamic Tables list |

## Rules and consequences

- The visibility toggle for a sensitive column explains in its tooltip that values stay masked for most people even when the column is shown.

- Sensitive columns are badged "Sensitive"; on employee and customer records their search and filter controls are disabled because sensitive values are kept out of search.

- A config needs a name, a resource, and a category.
- At least one column is required; the editor says “Add at least one column.”
- At least one filter bucket is required when filters are configured.
- **Visible** is what users see. Hiding a column keeps its settings.
- **Search** decides whether a column is searched by the list's search box. Turning it off
  removes the column from search results without hiding it.
- **Filter** adds a control to the list page; a bucket groups conditions.
- Column labels come from the property mapping, so rename a field there, not here.
- Every change is recorded in **Table Config Logs**.
- Table configs cannot be deleted from this page.

## If something goes wrong

**“Add at least one column.”**
The config has no columns. Add one before saving.

**“Add at least one filter bucket.”**
A filter is configured without a bucket. Add one, or remove the filter.

**A column is missing from a list page.**
Check **Visible** for that column in the config used by the page. If a different category
is selected on the list, a different config applies.

**A search does not find a value.**
Check **Search** for that column. Only columns marked for search are indexed.

**“Failed to load table configs.”** or **“Table config not found.”**
The page did not load, or the config was removed. Reload and try again.

## Why can't I see it?

The page needs permission to read table configs. If the item is missing from your sidebar,
your role does not include it. Ask the company owner to check your role on the
Permissions page.

## Mobile

Dynamic Tables is not part of the mobile app. Open the product in a desktop browser.

## Related pages

- [Categories](categories.md) — what a config belongs to.
- [Dynamic Properties](property-mappings.md) — where column labels and fields are defined.
- [Table Config Logs](table-config-logs.md) — the audit trail of these changes.

## Not available yet

- Deleting a table config.
- Copying a layout between categories.
- Per-employee column layouts.
