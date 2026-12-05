---
id: inventory-stock-imports
title: Stock Imports
kind: sidebar
group: Inventory
sidebar_item: Stock Imports
mobile: web-only
audience: [employee]
permissions: permission-based
depth: quick
related: [inventory-suppliers, inventory-warehouses, inventory-stocks, inventory-stock-transfers]
last_verified: 2026-12-05
---

# Stock Imports

## What is this page for?

A stock import records stock arriving in a warehouse: a supplier delivery, a return, or
opening stock. Saving the import adds the quantities immediately and writes the ledger
rows, so the stock is available as soon as the document exists.

## Where do I find it?

Open **Inventory** → **Stock Imports** in the sidebar.

The page is web-only. It is available to anyone whose role includes reading stock
imports; creating needs the create permission.

## What do I see?

A filter bar with a **Category** select, a **Branch** select, and a **Search** button.

Below it, a table with **Code**, the import name, **Product**, **Category**, **From**,
**To**, **Quantity**, **Type**, and **Status**.

The detail page shows the import name, **Warehouse**, **Category**, **Quantity**,
**Status**, the category fields under **Properties**, a **Lines** table with **Product**,
**Warehouse**, and **Quantity**, and a **Ledger** table with **Direction**, **Type**,
**Quantity**, and **At**.

An import is received when it is created; there is no draft state to return to.

## Buttons and destinations

| Control | Exact label | What it does | Destination |
|---|---|---|---|
| Add import | **Add** | Opens the form for a new import | Opens a separate form page |
| Row name | the import name | Opens the import detail page | Opens the import detail page |
| Add line | **Add line** | Adds a product and quantity row | Updates the form in place |
| Save | **Save Import** | Posts the import and increases stock | Opens the import detail page with a success message |
| Back | **Back to Stock Imports** | Returns to the list | Opens the Stock Imports list |

## Rules and consequences

- A document needs a category, a warehouse, and at least one line with a positive
  quantity.
- Saving is final: the quantities are added, ledger rows are written, and the document
  becomes **received** in the same step.
- The import cannot be edited or deleted afterwards. If the quantity was wrong, create
  an adjustment or an export rather than a second import.
- Lines must use stock rows from the chosen warehouse.
- Imports have no floor check: adding stock always succeeds when the document and lines
  are valid.

## If something goes wrong

**“Add at least one stock line with a positive quantity.”**
The document has no valid line. Add a product and a quantity above zero.

**“Failed to create stock import.”**
The import did not post and no stock changed. Check the fields and try again. If it keeps
failing, open **System** → **Help Center**.

**“Failed to load import form data.”**
The product and stock pickers did not load. Reload the page.

**“Failed to load stock imports.”** or **“Failed to load stock import.”**
The page did not load. Reload it.

**“Stock import not found.”**
The import was removed, or the link is stale. Go back to the list.

## Why can't I see it?

The page needs permission to read stock imports. If the item is missing from your
sidebar, your role does not include it. Ask the company owner to check your role on the
Permissions page.

## Mobile

Stock Imports is not part of the mobile app. Receiving happens from the Inventory
console or the import list on desktop.

## Related pages

- [Suppliers](suppliers.md) — where the stock arrives from.
- [Warehouses](warehouses.md) — the receiving location.
- [Stocks](stocks.md) — where the new quantities appear.
- [Stock Transfers](stock-transfers.md) — moving stock between warehouses.

## Not available yet

- Editing or deleting an import after saving.
- Dating an import in the past.
- Linking an import to a purchase order.
- Importing from the mobile app.
