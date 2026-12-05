---
id: console-inventory
title: Inventory
kind: sidebar
group: Operations
sidebar_item: null
mobile: both
audience: [employee]
permissions: permission-based
depth: quick
related: [operations, inventory-stocks, inventory-warehouses, inventory-stock-adjustments]
last_verified: 2026-12-05
---

# Inventory

## What is this page for?

The Inventory console is the warehouse work surface: it lists stock rows for one warehouse and
lets you adjust quantities, record a count, and add notes while you work the shelves.

## Where do I find it?

Open **Operations** → **Operations**, find the Inventory appointment for your warehouse, and
click **Launch**.

The console is also available on mobile from the **Operations** tab.

## What do I see?

- The stock list for the warehouse, with **Available** and pending quantities.
- An **All locations** view when the console can read across warehouses.
- An **Adjust stock** action with a note field (“Add a note for Other.”).
- A stock count area; it says “Add stock rows before starting a count” when the warehouse has no
  rows.

## Buttons and destinations

| Control | Exact label | What it does | Destination |
|---|---|---|---|
| Adjust | **Adjust** | Opens the adjustment for one stock row | Opens the adjustment form |
| Save adjustment | the save action | Records the adjustment and updates the quantity | Posts the action and refreshes |
| Note | the note field | Explains the adjustment | Saves with the adjustment |
| Filter | **All locations** | Widens the list beyond this warehouse | Updates the list in place |

## Rules and consequences

- The console is warehouse-scoped. Stock rows belong to one product in one warehouse.
- An adjustment writes a ledger row and changes the quantity immediately.
- A decrease cannot take units that are held by a pending action; the console reports the
  available number.
- Counts start from the listed rows; a warehouse with no rows cannot be counted.
- Adjustments post to **Stock Adjustments**, so the history stays auditable.

## If something goes wrong

**A decrease is refused.**
The available number is lower than the adjustment. Release a hold or reduce the quantity.

**“Add stock rows before starting a count.”**
The warehouse holds no stock rows. Receive stock with an import first.

**The quantity does not change.**
The adjustment did not save. Reload the console and check the row.

**The wrong warehouse is open.**
The console is tied to the appointment that launched it. Go back to **Operations** and launch the
right one.

## Why can't I see it?

Launching needs the operation's read permission and a role allowed by the console config. If the
Inventory row has no **Launch** button, read the reason beside it.

## Mobile

The Inventory console runs in the mobile app from the **Operations** tab.

## Related pages

- [Stocks](../inventory/stocks.md) — the read-only company view.
- [Warehouses](../inventory/warehouses.md) — the location being worked.
- [Stock Adjustments](../inventory/stock-adjustments.md) — the documents adjustments write.

## Not available yet

- Cycle counts with a handheld scanner.
- Bulk adjustment across many rows in one step.
- Working several warehouses at once.
