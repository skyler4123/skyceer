---
id: inventory-stock-adjustments
title: Stock Adjustments
kind: sidebar
group: Inventory
sidebar_item: Stock Adjustments
mobile: web-only
audience: [employee]
permissions: permission-based
depth: quick
related: [inventory-stocks, inventory-warehouses, inventory-stock-exports]
last_verified: 2026-12-05
---

# Stock Adjustments

## What is this page for?

A stock adjustment corrects a stock quantity without a sale, transfer, or supplier
document: damage found in a count, a miscount, stock found behind a shelf. You state the
direction — **Increase** or **Decrease** — and a reason, and the correction is posted
immediately.

## Where do I find it?

Open **Inventory** → **Stock Adjustments** in the sidebar.

The page is web-only. It is available to anyone whose role includes reading stock
adjustments; creating needs the create permission.

## What do I see?

A filter bar with a **Category** select and a **Search** button.

Below it, a table with **Code**, the adjustment name, **Direction**, **Category**,
**Quantity**, and **Status**.

The detail page shows the adjustment name, **Warehouse**, **Category**, **Quantity**,
**Status**, **Direction**, **Reason**, the category fields under **Properties**, a
**Lines** table with **Product**, **Warehouse**, and **Quantity**, and a **Ledger**
table with **Direction**, **Type**, **Quantity**, and **At**.

An adjustment is completed when it is created; there is no draft state to return to.

## Buttons and destinations

| Control | Exact label | What it does | Destination |
|---|---|---|---|
| Add adjustment | **Add** | Opens the form for a new adjustment | Opens a separate form page |
| Row name | the adjustment name | Opens the adjustment detail page | Opens the adjustment detail page |
| Add line | **Add line** | Adds a product and quantity row | Updates the form in place |
| Save | **Save Adjustment** | Posts the adjustment and changes stock | Opens the adjustment detail page with a success message |
| Back | **Back to Stock Adjustments** | Returns to the list | Opens the Stock Adjustments list |

## Rules and consequences

- A document needs a category, a warehouse, a direction (**Increase** or **Decrease**), and
  at least one line with a positive quantity.
- The reason is optional and can be at most 500 characters. Write it anyway: it is the
  only explanation for the correction that a reviewer will see.
- **Increase** adds the quantities. **Decrease** removes them and is checked against
  available stock, so it cannot take units already held by a pending action.
- Saving is final: ledger rows are written and the document becomes **completed**.
- The adjustment cannot be edited or deleted afterwards. Make a second adjustment in the
  opposite direction if the first was wrong.
- Lines must use stock rows from the chosen warehouse.

## If something goes wrong

**“Add at least one stock line with a positive quantity.”**
The document has no valid line. Add a product and a quantity above zero.

**“Insufficient stock: available N, need M.”**
A **Decrease** tried to take more than is free. Lower the quantity, release a hold, or
receive stock first.

**“Failed to create stock adjustment.”**
The adjustment did not post and no stock changed. Check the fields and try again.

**“Failed to load adjustment form data.”**
The product and stock pickers did not load. Reload the page.

**“Failed to load stock adjustments.”** or **“Failed to load stock adjustment.”**
The page did not load. Reload it.

**“Stock adjustment not found.”**
The adjustment was removed, or the link is stale. Go back to the list.

**A count does not match the system.**
Adjustments change the system quantity to match the correction you post; they do not
import a count. Use the Inventory console to review the current number first.

## Why can't I see it?

The page needs permission to read stock adjustments. If the item is missing from your
sidebar, your role does not include it. Ask the company owner to check your role on the
Permissions page.

## Mobile

Stock Adjustments is not part of the mobile app. The Inventory console can adjust stock
per warehouse, but this document list is desktop-only.

## Related pages

- [Stocks](stocks.md) — the quantities these documents change.
- [Warehouses](warehouses.md) — the location of the correction.
- [Stock Exports](stock-exports.md) — removing stock under a document.

## Not available yet

- Editing or deleting an adjustment after saving.
- Posting a count sheet that creates adjustments automatically.
- Adjustments from the mobile app.
