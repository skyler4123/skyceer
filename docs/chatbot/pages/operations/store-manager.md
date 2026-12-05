---
id: console-store-manager
title: Store Manager
kind: sidebar
group: Operations
sidebar_item: null
mobile: both
audience: [employee]
permissions: permission-based
depth: quick
related: [operations, sales-orders, inventory-stocks, attendance-days]
last_verified: 2026-12-05
---

# Store Manager

## What is this page for?

Store Manager is the branch's command screen for one business day. It brings orders, cashiers,
shelf levels, and buyers into one view so a manager can see what needs attention without opening
five pages.

## Where do I find it?

Open **Operations** → **Operations**, find the Store Manager appointment for your branch, and
click **Launch**.

The console is also available on mobile from the **Operations** tab.

## What do I see?

- The branch and the day.
- **All Orders** for the day, with their channel and status.
- **Cashiers** and who is assigned.
- Shelves and products **above their minimum**, so restocking targets stand out.
- **Buyers** and bay assignments where the branch uses them.

Store Manager refreshes on its own about once a minute, and has a manual refresh.

## Buttons and destinations

| Control | Exact label | What it does | Destination |
|---|---|---|---|
| Open order | an order row | Opens the order | Opens the order detail |
| Filter | the order filter | Narrows by channel or status | Updates the list in place |
| Refresh | the refresh action | Reloads the day's figures | Updates the page in place |

## Rules and consequences

- The console is branch-scoped. A branch that cannot be resolved shows “Branch not resolved”.
- The figures describe one day, not a range.
- Shelf warnings compare stock against the configured minimum; a product with no minimum is not
  flagged.
- The console reads records; correcting an order or stock is done on its own page.
- A supplier must exist before supplier-related actions work: “Add a supplier first”.

## If something goes wrong

**“Branch not resolved.”**
The console could not resolve the branch. Check the operation appointment and the branch.

**“All shelves above their minimum” stays empty.**
No product is below its minimum, or no minimum is configured.

**“Add a supplier first.”**
The action needs a supplier. Create one in **Inventory** → **Suppliers**.

**The numbers are a few minutes old.**
Store Manager refreshes about every minute. Use the manual refresh for the current state.

## Why can't I see it?

Launching needs the operation's read permission and a role allowed by the console config. If the
Store Manager row has no **Launch** button, read the reason beside it.

## Mobile

Store Manager runs in the mobile app from the **Operations** tab.

## Related pages

- [Operations](operations.md) — where the console is launched.
- [Orders](../sales/orders.md) — the sales shown for the day.
- [Stocks](../inventory/stocks.md) — the quantities behind the shelf warnings.
- [Attendance Days](../attendance/attendance-days.md) — who is working.

## Not available yet

- Closing the till or a cash shift from this console.
- A multi-day comparison.
- Approving discounts from the console.
