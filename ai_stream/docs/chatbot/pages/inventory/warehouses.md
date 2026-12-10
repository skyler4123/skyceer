---
id: inventory-warehouses
title: Warehouses
kind: sidebar
group: Inventory
sidebar_item: Warehouses
mobile: web-only
audience: [employee]
permissions: permission-based
depth: quick
related: [inventory-stocks, inventory-stock-transfers, inventory-stock-pendings]
last_verified: 2026-12-05
---

# Warehouses

## What is this page for?

A warehouse is a stock location: the place that holds quantities for products. Every
stock row belongs to one product in one warehouse, and the Inventory console adjusts
stock per warehouse.

Use this page to create a warehouse, assign it to a branch, and see what it currently
holds.

## Where do I find it?

Open **Inventory** → **Warehouses** in the sidebar.

The page is web-only. It is available to anyone whose role includes reading warehouses;
creating and editing need the matching create and update permissions.

## What do I see?

A filter bar with a **Category** select and a **Search** button.

Below it, a table. The columns come from the Dynamic Tables configuration for this page;
by default they are **Warehouse Name**, **Code**, **Type**, and **Status**, and
**Category** is inserted after the name.

- The warehouse name links to its detail page. An unnamed warehouse shows “Unnamed
  Warehouse”.
- The edit pencil sits at the end of each row.
- Page controls at the bottom move between pages.

The warehouse detail page shows the code badge, **Type**, **Status**, **Category**,
**Branch**, **Phone**, **Email**, and the category fields under **Properties**. A
**Stocks in this warehouse** table lists **Product**, **Quantity**, **Pending**, and
**Available**, with **View all stocks** and **Edit Warehouse**.

## Buttons and destinations

| Control | Exact label | What it does | Destination |
|---|---|---|---|
| Add warehouse | **Add** | Opens the form for a new warehouse | Opens a separate form page |
| Row name | the warehouse name | Opens the warehouse detail page | Opens the warehouse detail page |
| Edit | pencil icon or **Edit Warehouse** | Opens the edit form | Opens a separate edit page |
| Save new warehouse | **Save Warehouse** | Creates the warehouse | Returns to the detail page with a success message |
| Save changes | **Save Changes** | Saves the edited fields | Returns to the detail page with a success message |
| Cancel | **Cancel** | Leaves without saving | Returns to the previous page |
| Back | **Back to Warehouses** | Returns to the list | Opens the Warehouses list |
| View stocks | **View all stocks** | Opens the full stock list | Opens **Inventory** → **Stocks** |

## Rules and consequences

- A warehouse name is required.
- The business type is required.
- The branch is optional. A warehouse with no branch is not tied to a branch, which
  matters when a console works per branch.
- The category decides which extra fields appear under **Properties**.
- The **Stocks in this warehouse** table is read-only. Quantities change through the
  Inventory console, stock imports and exports, transfers, and adjustments.
- Warehouses cannot be deleted from this page.

## If something goes wrong

**The form will not submit and the name field is highlighted.**
A warehouse name is required.

**A warehouse is missing from a console.**
Check its **Branch** first. A console tied to a branch uses warehouses for that branch;
a warehouse with no branch is not picked up by branch-scoped work.

**“Failed to load warehouses.”**
The list did not load. Reload the page. If it keeps failing, open **System** → **Help
Center**.

**“Failed to load warehouse.”** or **“Warehouse not found.”**
The warehouse may have been removed, or the page did not load. Go back to
**Inventory** → **Warehouses** and open it again.

**“No stock yet.”**
The warehouse holds no stock rows. Open **Inventory** → **Stocks** or use a stock import
to receive quantities.

## Why can't I see it?

The page needs permission to read warehouses. If the item is missing from your sidebar,
your role does not include it. Ask the company owner to check your role on the
Permissions page. **Add** and the edit pencil need separate create and update
permissions.

## Mobile

Warehouses is not part of the mobile app. The Inventory console on mobile works with the
warehouse you open.

## Related pages

- [Stocks](stocks.md) — the product quantities per warehouse.
- [Stock Transfers](stock-transfers.md) — moving stock between warehouses.
- [Stock Pendings](stock-pendings.md) — units held for a pending action.

## Not available yet

- Deleting a warehouse.
- Setting capacity or opening hours.
- Editing warehouses from the mobile app.
