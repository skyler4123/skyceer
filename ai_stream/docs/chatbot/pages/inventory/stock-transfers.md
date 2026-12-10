---
id: inventory-stock-transfers
title: Stock Transfers
kind: sidebar
group: Inventory
sidebar_item: Stock Transfers
mobile: web-only
audience: [employee]
permissions: permission-based
depth: quick
related: [inventory-warehouses, inventory-stocks, inventory-stock-pendings, inventory-stock-imports]
last_verified: 2026-12-05
---

# Stock Transfers

## What is this page for?

A stock transfer moves stock from one warehouse to another in two phases. You create
the transfer and add lines, **Initiate** it to hold the units in the source warehouse,
then **Receive** it to take them out of the source and add them to the destination.

Holding first is what makes a transfer safe: while it is initiated, the units are still
on the source shelf but are no longer available to sell.

## Where do I find it?

Open **Inventory** → **Stock Transfers** in the sidebar.

The page is web-only. It is available to anyone whose role includes reading stock
transfers; creating needs create, and initiating, receiving, and editing need update.

## What do I see?

A filter bar with a **Category** select, a **Branch** select, and a **Search** button.

Below it, a table with **Code**, the transfer name, **Product**, **Category**, **From**,
**To**, **Quantity**, **Type**, and **Status**.

The detail page shows the transfer name, **From** and **To** warehouses, **Status**,
**Type**, a **Lines** table of product and quantity, and a **Ledger** table of the
movements.

Action buttons change with the status:

- A draft transfer shows **Initiate**.
- An initiated transfer shows **Receive** and **Cancel**.
- A received or cancelled transfer shows no actions.

## Buttons and destinations

| Control | Exact label | What it does | Destination |
|---|---|---|---|
| Add transfer | **Add** | Opens the form for a new transfer | Opens a separate form page |
| Row name | the transfer name | Opens the transfer detail page | Opens the transfer detail page |
| Add line | **Add line** | Adds a product and quantity row | Updates the form in place |
| Save draft | **Save Transfer** | Saves the transfer with its lines | Returns to the detail page with a message |
| Edit | **Edit Transfer** | Opens the form while the transfer is still a draft | Opens a separate edit page |
| Save changes | **Save Changes** | Saves the edited transfer | Returns to the detail page |
| Initiate | **Initiate** | Holds the units in the source warehouse | Posts the action and refreshes |
| Receive | **Receive** | Moves the units into the destination warehouse | Posts the action and refreshes |
| Cancel | **Cancel** | Releases the holds and cancels the transfer | Posts the action and refreshes |
| Back | **Back to Stock Transfers** | Returns to the list | Opens the Stock Transfers list |

## Rules and consequences

- The source and destination warehouses must differ.
- At least one line is required, and every line needs a positive quantity.
- **Initiate** holds each line in the source warehouse. The units stay on the shelf but
  disappear from available-to-sell. If any line lacks stock, every hold is released and
  the transfer stays uninitiated with no leftover holds.
- **Receive** releases the holds, removes the quantities from the source, and adds them
  to the destination. A destination stock row is created if it does not exist yet.
- **Cancel** works only on an initiated transfer. It releases the holds and marks the
  transfer cancelled; the units become available again.
- Only a draft or pending transfer can be edited. Once initiated, the lines are fixed.
- A received transfer cannot be cancelled or edited.
- Every phase writes ledger rows, so the movement history is complete.

## If something goes wrong

**“Source and destination warehouses must differ.”**
Pick a different destination warehouse.

**“Add at least one stock line with a positive quantity.”**
Add a product line and give it a quantity above zero.

**“Transfer is already initiated, only draft/pending transfers can be edited.”**
The transfer has been initiated. Its lines are fixed; cancel it and create a new one if
the quantities are wrong.

**“Transfer must be initiated before receiving (current: draft).”**
Press **Initiate** first, then **Receive**.

**“Only initiated transfers can be cancelled (current: received).”**
The transfer has already been received. It cannot be cancelled; create a reverse
transfer if the stock must go back.

**“Transfer has no stock lines.”**
The transfer was saved without lines. Edit it, add lines, and initiate again.

**“Transfer action failed.”**
The phase did not complete and the stock was not changed. Reload the page and try again.

**“Failed to load stock transfers.”** or **“Failed to load stock transfer.”**
The page did not load. Reload it.

## Why can't I see it?

The page needs permission to read stock transfers. If the item is missing from your
sidebar, your role does not include it. Ask the company owner to check your role on the
Permissions page.

## Mobile

Stock Transfers is not part of the mobile app. Transfers created by other flows still
appear in this list.

## Related pages

- [Warehouses](warehouses.md) — the source and destination locations.
- [Stocks](stocks.md) — quantities per warehouse.
- [Stock Pendings](stock-pendings.md) — the holds an initiated transfer creates.
- [Stock Imports](stock-imports.md) — receiving stock from outside.

## Not available yet

- Receiving part of a transfer; all lines move together.
- Scheduling a transfer for a later date.
- Automatic replenishment suggestions.
- Transfers from the mobile app.
