---
id: sales-purchases
title: Purchases
kind: sidebar
group: Sales
sidebar_item: Purchases
mobile: web-only
audience: [employee]
permissions: permission-based
depth: quick
related: [inventory-suppliers, inventory-stock-imports, sales-tickets, sales-invoices]
last_verified: 2026-12-05
---

# Purchases

## What is this page for?

A purchase is the company buying something: stock from a supplier, equipment, a service.
It records the supplier, what is needed, and the items with quantities and unit prices,
then moves through an approval workflow.

## Where do I find it?

Open **Sales** → **Purchases** in the sidebar.

The page is web-only. It is available to anyone whose role includes reading purchases;
creating needs create, and editing, approving, or rejecting need update.

## What do I see?

A filter bar with a **Category** select and a **Search** button.

Below it, a table with **Name**, **Code**, **Status**, and **Category**.

- The purchase name links to its detail page.
- The edit pencil sits at the end of each row.
- Page controls at the bottom move between pages.

The purchase detail page shows **Category**, **Supplier**, **Needed By**, **Total**,
**Workflow**, **History**, the category fields under **Properties**, and an **Items**
table with **Item**, **Quantity**, **Unit Price**, and **Total**.

On the detail page, when the purchase is awaiting a decision, an approval bar appears
with an optional **Note (optional)** field and **Approve**, **Reject**, and **Rework**.

## Buttons and destinations

| Control | Exact label | What it does | Destination |
|---|---|---|---|
| Add purchase | **Add** | Opens the form for a new purchase | Opens a separate form page |
| Row name | the purchase name | Opens the purchase detail page | Opens the purchase detail page |
| Edit | pencil icon or **Edit Purchase** | Opens the form, where items are added | Opens a separate edit page |
| Add item | **Add Item** | Adds an item line with quantity and unit price | Updates the edit form in place |
| Save new purchase | **Save Purchase** | Creates the purchase header | Returns to the detail page with a success message |
| Save changes | **Save Changes** | Saves the header and the item lines | Returns to the detail page with a success message |
| Approve | **Approve** | Advances the purchase to the next step | Posts the action and refreshes |
| Reject | **Reject** | Stops the purchase with the note | Posts the action and refreshes |
| Rework | **Rework** | Sends the purchase back for changes | Posts the action and refreshes |
| Back | **Back to Purchases** | Returns to the list | Opens the Purchases list |

## Rules and consequences

- The create form captures the header only: name, category, supplier, needed by,
  currency, description. **Items are added on the edit page** with **Add Item**.
- The item total is quantity multiplied by unit price. The document total is the sum of
  the lines.
- The workflow is not edited here. Only **Approve**, **Reject**, and **Rework** move it,
  and the optional note is recorded in the history.
- The supplier is optional, but a purchase without one cannot be traced to a partner.
- The category decides which workflow applies and which extra fields appear.
- Purchases cannot be deleted from this page.

## If something goes wrong

**The purchase has no items.**
Open it, use **Edit Purchase**, then **Add Item** for each line and save.

**“Failed to advance purchase.”**
The approval did not go through. Reload the page; if the purchase already moved, the
buttons reflect the new step.

**The Approve button is missing.**
The purchase is not at a step that needs your decision, or your role lacks update
permission.

**“Failed to load purchases.”** or **“Failed to load purchase.”**
The page did not load. Reload it.

**“Purchase not found.”**
The purchase was removed, or the link is stale. Go back to the list.

## Why can't I see it?

The page needs permission to read purchases. If the item is missing from your sidebar,
your role does not include it. Approving needs update permission on purchases. Ask the
company owner to check your role on the Permissions page.

## Mobile

Purchases is not part of the mobile app. Open the product in a desktop browser.

## Related pages

- [Suppliers](../inventory/suppliers.md) — who the purchase is from.
- [Stock Imports](../inventory/stock-imports.md) — receiving the stock a purchase covers.
- [Tickets](tickets.md) — the same approval pattern for support work.
- [Invoices](invoices.md) — the selling side of the same money flow.

## Not available yet

- Adding items while creating a purchase; items are added on the edit page.
- Deleting a purchase.
- Turning an approved purchase into a stock import automatically.
- Purchases from the mobile app.
