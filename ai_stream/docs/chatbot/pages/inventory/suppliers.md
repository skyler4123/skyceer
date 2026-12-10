---
id: inventory-suppliers
title: Suppliers
kind: sidebar
group: Inventory
sidebar_item: Suppliers
mobile: web-only
audience: [employee]
permissions: permission-based
depth: quick
related: [inventory-stock-imports, inventory-warehouses, catalog-products]
last_verified: 2026-12-05
---

# Suppliers

## What is this page for?

A supplier is the company that delivers stock or services: a packaging vendor, a
distributor, a wholesaler. Suppliers hold contact details and a category, so purchasing
and receiving can point at a real partner.

## Where do I find it?

Open **Inventory** → **Suppliers** in the sidebar.

The page is web-only. It is available to anyone whose role includes reading suppliers;
creating and editing need the matching create and update permissions.

## What do I see?

A filter bar with a **Category** select and a **Search** button.

Below it, a table. The columns come from the Dynamic Tables configuration for this page;
by default they are **Supplier Name**, **Code**, and **Status**, and **Category** is
inserted after the name.

- The supplier name links to its detail page. An unnamed supplier shows “Unnamed
  Supplier”.
- The edit pencil sits at the end of each row.
- Page controls at the bottom move between pages.

The supplier detail page shows the code badge, **Type**, **Status**, **Category**,
**Phone**, **Email**, and any category-specific fields under **Properties**.

## Buttons and destinations

| Control | Exact label | What it does | Destination |
|---|---|---|---|
| Add supplier | **Add** | Opens the form for a new supplier | Opens a separate form page |
| Row name | the supplier name | Opens the supplier detail page | Opens the supplier detail page |
| Edit | pencil icon or **Edit Supplier** | Opens the edit form | Opens a separate edit page |
| Save new supplier | **Save Supplier** | Creates the supplier and its code | Returns to the detail page with a success message |
| Save changes | **Save Changes** | Saves the edited fields | Returns to the detail page with a success message |
| Cancel | **Cancel** | Leaves without saving | Returns to the previous page |
| Back | **Back to Suppliers** | Returns to the list | Opens the Suppliers list |

## Rules and consequences

- A supplier name is required, must be unique inside the company, and can be at most 255
  characters.
- The business type is required.
- A code is generated automatically when the supplier is created, in the form `SU-`
  followed by eight characters. The form does not let you type one, and the code is not
  edited later.
- The description can be at most 5,000 characters.
- The category decides which extra fields appear under **Properties**.
- Suppliers cannot be deleted from this page.
- A supplier cannot be attached to a product from the product form yet.

## If something goes wrong

**The form will not submit and the name field is highlighted.**
A supplier name is required.

**“Name has already been taken.”**
Another supplier in the company already uses that name.

**“Code has already been taken.”**
Rare, because the code is generated. Reload the page and save again; a new code is
created.

**“Failed to load suppliers.”**
The list did not load. Reload the page. If it keeps failing, open **System** → **Help
Center**.

**“Failed to load supplier.”** or **“Supplier not found.”**
The supplier may have been removed, or the page did not load. Go back to
**Inventory** → **Suppliers** and open it again.

**A product has no supplier.**
Assigning a default supplier to a product is not available in the product form yet.

## Why can't I see it?

The page needs permission to read suppliers. If the item is missing from your sidebar,
your role does not include it. Ask the company owner to check your role on the
Permissions page. **Add** and the edit pencil need separate create and update
permissions.

## Mobile

Suppliers is not part of the mobile app. Open the product in a desktop browser.

## Related pages

- [Stock Imports](stock-imports.md) — receiving stock from a delivery.
- [Warehouses](warehouses.md) — where the delivered stock lands.
- [Products](../catalog/products.md) — the items a supplier provides.

## Not available yet

- Editing the supplier code.
- Assigning a default supplier to a product.
- Deleting a supplier.
- Supplier price lists or purchase history on the detail page.
