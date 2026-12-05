---
id: inventory-stocks
title: Stocks
kind: sidebar
group: Inventory
sidebar_item: Stocks
mobile: web-only
audience: [employee]
permissions: permission-based
depth: quick
related: [inventory-warehouses, inventory-stock-transfers, inventory-stock-pendings]
last_verified: 2026-12-05
---

# Stocks

## What is this page for?

A stock row is one product in one warehouse: how many units are on hand, how many are
held by a pending action, and the status of that row. This page is the company-wide
read-only view of those rows.

Quantities are not edited here. They change through the Inventory console, imports,
exports, transfers, adjustments, and pending holds.

## Where do I find it?

Open **Inventory** → **Stocks** in the sidebar.

The page is web-only and always read-only. It is available to anyone whose role includes
reading stocks.

## What do I see?

A filter bar with a **Category** select, a **Branch** select starting at “All
Branches”, and a **Search** button.

Below it, a table. The columns come from the Dynamic Tables configuration for this page;
by default they are **Stock Name**, **Product**, **Category**, **Warehouse**,
**Quantity**, **Pending**, **Type**, and **Status**.

- Rows are **not clickable**; there is no stock detail page.
- **Quantity** is the units recorded on hand.
- **Pending** is the units held by pending actions, such as a stock hold or a pending
  transfer.
- **Status** is the status of the stock row itself. It is not the Inventory console's
  “In stock / Low / Out” badge, which compares quantity against a threshold.
- Page controls at the bottom move between pages.

## Buttons and destinations

| Control | Exact label | What it does | Destination |
|---|---|---|---|
| Filter | **Category** select | Limits the list to one category | Reloads the list with the filter |
| Filter | **Branch** select | Limits the list to one branch | Reloads the list with the filter |
| Search | **Search** | Applies the search and filters | Reloads the list in place |

There are no buttons on this page that change a quantity.

## Rules and consequences

- This page only reads. No button here edits stock.
- One row exists per product per warehouse. A product with stock in three warehouses has
  three rows.
- **Quantity** and **Pending** are different numbers. Pending units are still on hand but
  are not available to promise.
- **Available** is not a column on this list. It appears on the warehouse and product
  detail pages as quantity minus pending, never below zero.
- The **Status** column describes the stock row, not the console badge.
- Filters are kept in the address bar, so a reload or a shared link opens the same list.

## If something goes wrong

**A quantity looks wrong.**
Check the stock's movements in the Inventory console. A pending hold, an unposted export,
or an adjustment can explain the difference before you treat it as a bug.

**Pending is higher than zero but nothing is happening.**
Open [Stock Pendings](stock-pendings.md) and look for a hold on that product and
warehouse. A pending hold keeps those units unavailable until it is released or
cancelled.

**The list is empty for a branch.**
That branch's warehouses hold no stock rows, or the category filter is hiding them.
Choose “All Branches” and clear the category, then search again.

**“Failed to load stocks.”**
The list did not load. Reload the page. If it keeps failing, open **System** → **Help
Center**.

## Why can't I see it?

The page needs permission to read stocks. If the item is missing from your sidebar, your
role does not include it. Ask the company owner to check your role on the Permissions
page.

## Mobile

Stocks is not part of the mobile app. Stock work happens in the Inventory console, which
is available on mobile from the **Operations** tab.

## Related pages

- [Warehouses](warehouses.md) — the locations these rows belong to.
- [Stock Transfers](stock-transfers.md) — movement between warehouses.
- [Stock Pendings](stock-pendings.md) — units held by pending actions.
- **Operations** → **Inventory** — the console that adjusts stock.

## Not available yet

- Opening a stock detail page or stock history from this list.
- Editing quantities directly from this page.
- A stock take or cycle-count screen.
