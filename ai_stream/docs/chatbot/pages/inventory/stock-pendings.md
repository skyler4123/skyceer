---
id: inventory-stock-pendings
title: Stock Pendings
kind: sidebar
group: Inventory
sidebar_item: Stock Pendings
mobile: web-only
audience: [employee]
permissions: permission-based
depth: quick
related: [inventory-stocks, inventory-warehouses, inventory-stock-transfers]
last_verified: 2026-12-05
---

# Stock Pendings

## What is this page for?

A stock pending is a hold on units of one product in one warehouse. The units stay on
hand but are reserved for a future action, so they cannot be promised to someone else.
When the action happens the hold is released; when it falls through the hold is
cancelled and the units become available again.

The POS and stock transfers create their own holds. This page is for the holds you
create by hand and for reviewing all holds on the company.

## Where do I find it?

Open **Inventory** → **Stock Pendings** in the sidebar.

The page is web-only. It is available to anyone whose role includes reading stock
pendings; creating, editing, releasing, and cancelling need the matching permissions.

## What do I see?

A filter bar with a **Warehouse** select, a **Status** select, and a **Search** button.
Both selects start at “All”.

Below it, a table with **Name**, **Product**, **Warehouse**, **Quantity**, **Status**,
**Type**, **Held At**, and **Released At**.

The **Hold Stock** button sits at the top right.

The detail page shows the hold's name and reason, then **Product**, **Warehouse**,
**Quantity**, **Status**, **Type**, **Held At**, and **Released At**, a **Ledger** table
of the movements, and **Release** / **Cancel** buttons while the hold is active.

## Buttons and destinations

| Control | Exact label | What it does | Destination |
|---|---|---|---|
| Hold stock | **Hold Stock** | Opens the form for a new hold | Opens a separate form page |
| Row name | the hold name | Opens the hold detail page | Opens the hold detail page |
| Save new hold | **Create** | Creates the hold and reserves the units | Returns to the list or detail with a message |
| Release | **Release** | Completes the hold and frees the reservation | Posts the action and refreshes |
| Cancel | **Cancel** (detail page) | Cancels the hold and frees the reservation | Posts the action and refreshes |
| Edit | **Edit Stock Pending** | Opens the form for the hold's name and reason | Opens a separate edit page |
| Save edit | **Save Changes** | Saves the name and reason only | Returns to the detail page with a message |
| Back | **Back to Stock Pendings** | Returns to the list | Opens the Stock Pendings list |

## Rules and consequences

- A hold needs a stock row, a quantity greater than zero, and a type of **Manual** or
  **Event**. The form only creates those two types; the POS and transfers create their
  own.
- The quantity cannot exceed what is available. If it does, the hold is refused with
  “Insufficient stock to hold: available N, need M” and nothing is saved.
- Once held, the quantity, stock, warehouse, and type are fixed. Only the name and reason
  can be edited.
- **Release** sets the status to completed and frees the reservation. **Cancel** sets it
  to cancelled and also frees it.
- The buttons appear only while the hold is active. A released or cancelled hold shows no
  actions.
- Every hold, release, and cancel writes a row in the hold's **Ledger**.
- The held units stay visible in **Pending** on the stock row while the hold is active.

## If something goes wrong

**“Insufficient stock to hold: available N, need M.”**
The warehouse does not have enough available units. Lower the quantity, release another
hold, or receive stock first.

**“Quantity must be greater than 0.”**
Enter a whole number above zero.

**“Business type must be manual or event.”**
The form only accepts those two types. Reload the page and create the hold again.

**“Quantity, stock and business type are immutable once held.”**
You tried to change a fixed field on an existing hold. Only the name and reason can be
edited; cancel the hold and create a new one if the quantity is wrong.

**“Pending is already released, only draft/holding pendings can be edited.”**
The hold has already been released or cancelled. Its name and reason can no longer be
changed.

**“Pending action failed.”**
The release or cancel did not complete. Reload the page and try again.

**“Failed to load stock pendings.”**
The list did not load. Reload the page.

**“Stock pending created” / “Stock pending updated” / “Pending released” /
“Pending cancelled”**
These are success messages, not errors.

## Why can't I see it?

The page needs permission to read stock pendings. If the item is missing from your
sidebar, your role does not include it. Ask the company owner to check your role on the
Permissions page.

## Mobile

Stock Pendings is not part of the mobile app. Holds are created automatically by the POS
and transfers; manual holds are web-only.

## Related pages

- [Stocks](stocks.md) — where the pending quantity appears.
- [Warehouses](warehouses.md) — the location the units are held in.
- [Stock Transfers](stock-transfers.md) — transfers create their own holds.

## Not available yet

- Creating a hold for several products at once.
- Extending or shortening an existing hold; cancel and create a new one.
- Editing a hold from the mobile app.
- Scheduling a release for a future date.
