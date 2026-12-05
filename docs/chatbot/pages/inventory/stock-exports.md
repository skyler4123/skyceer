---
id: inventory-stock-exports
title: Stock Exports
kind: sidebar
group: Inventory
sidebar_item: Stock Exports
mobile: web-only
audience: [employee]
permissions: permission-based
depth: quick
related: [inventory-stocks, inventory-warehouses, inventory-stock-adjustments, inventory-stock-transfers]
last_verified: 2026-12-05
---

# Stock Exports

## What is this page for?

A stock export records stock leaving a warehouse outside a sale: a write-off, a sample,
a return to a supplier. Saving the export removes the quantities immediately and writes
the ledger rows.

## Where do I find it?

Open **Inventory** → **Stock Exports** in the sidebar.

The page is web-only. It is available to anyone whose role includes reading stock
exports; creating needs the create permission.

## What do I see?

A filter bar with a **Category** select, a **Branch** select, and a **Search** button.

Below it, a table with **Code**, the export name, **Product**, **Category**, **From**,
**To**, **Quantity**, **Type**, and **Status**.

The detail page shows the export name, **Warehouse**, **Category**, **Quantity**,
**Status**, the category fields under **Properties**, a **Lines** table with **Product**,
**Warehouse**, and **Quantity**, and a **Ledger** table with **Direction**, **Type**,
**Quantity**, and **At**.

An export is shipped when it is created; there is no draft state to return to.

## Buttons and destinations

| Control | Exact label | What it does | Destination |
|---|---|---|---|
| Add export | **Add** | Opens the form for a new export | Opens a separate form page |
| Row name | the export name | Opens the export detail page | Opens the export detail page |
| Add line | **Add line** | Adds a product and quantity row | Updates the form in place |
| Save | **Save Export** | Posts the export and removes stock | Opens the export detail page with a success message |
| Back | **Back to Stock Exports** | Returns to the list | Opens the Stock Exports list |

## Rules and consequences

- A document needs a category, a warehouse, and at least one line with a positive
  quantity.
- Saving is final: the quantities are removed, ledger rows are written, and the document
  becomes **shipped** in the same step.
- Each line is checked against what is available. The export cannot take units that are
  already held by a pending action; if it tries, the whole document is rolled back and no
  stock changes.
- The export cannot be edited or deleted afterwards.
- Lines must use stock rows from the chosen warehouse.

## If something goes wrong

**“Insufficient stock: available N, need M.”**
The warehouse does not have that many free units. Lower the quantity, release a hold, or
receive stock first.

**“Insufficient stock to hold: available N, need M.”**
A related hold consumed the units while the form was open. Reload the page and check the
stock row.

**“Add at least one stock line with a positive quantity.”**
The document has no valid line. Add a product and a quantity above zero.

**“Failed to create stock export.”**
The export did not post and no stock changed. Check the lines and try again.

**“Failed to load export form data.”**
The product and stock pickers did not load. Reload the page.

**“Failed to load stock exports.”** or **“Failed to load stock export.”**
The page did not load. Reload it.

**“Stock export not found.”**
The export was removed, or the link is stale. Go back to the list.

## Why can't I see it?

The page needs permission to read stock exports. If the item is missing from your
sidebar, your role does not include it. Ask the company owner to check your role on the
Permissions page.

## Mobile

Stock Exports is not part of the mobile app. Open the product in a desktop browser.

## Related pages

- [Stocks](stocks.md) — where the removed quantities came from.
- [Warehouses](warehouses.md) — the source location.
- [Stock Adjustments](stock-adjustments.md) — correcting a quantity without a document.
- [Stock Transfers](stock-transfers.md) — moving stock between warehouses.

## Not available yet

- Editing or deleting an export after saving.
- Exporting to a supplier as a return document.
- Exporting from the mobile app.
