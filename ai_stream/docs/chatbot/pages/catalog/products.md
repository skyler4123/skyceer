---
id: catalog-products
title: Products
kind: sidebar
group: Catalog
sidebar_item: Products
mobile: web-only
audience: [employee]
permissions: permission-based
depth: quick
related: [catalog-brands, catalog-services, inventory-stocks, tax-codes]
last_verified: 2026-12-05
---

# Products

## What is this page for?

Products are the physical and digital items the company sells. Each product belongs to
a category, can carry its own tax code, and shows its stock across warehouses. The POS
catalog and stock records are built from these products.

Use it to add a product, choose how it is taxed, and see where it is in stock.

## Where do I find it?

Open **Catalog** → **Products** in the sidebar.

The page is web-only. It is available to anyone whose role includes reading products;
creating and editing need the matching create and update permissions.

## What do I see?

A filter bar with a **Category** select, a **Branch** select starting at “All
Branches”, and a **Search** button.

Below it, a table. The columns come from the Dynamic Tables configuration for this
page; by default they are **Product Name**, **Product Code**, and **Status**, and
**Category** is inserted after the name.

- The product name links to its detail page. An unnamed product shows “Unnamed
  Product”.
- The edit pencil sits at the end of each row.
- Page controls at the bottom move between pages.

The product detail page shows the code badge, **Type**, **Status**, **Category**,
**Tax**, the category fields under **Properties**, and a **Stocks of this product**
table with **Warehouse**, **Quantity**, **Pending**, and **Available**.

## Buttons and destinations

| Control | Exact label | What it does | Destination |
|---|---|---|---|
| Add product | **Add** | Opens the form for a new product | Opens a separate form page |
| Row name | the product name | Opens the product detail page | Opens the product detail page |
| Edit | pencil icon or **Edit Product** | Opens the edit form | Opens a separate edit page |
| Save new product | **Save Product** | Creates the product | Returns to the detail page with a success message |
| Save changes | **Save Changes** | Saves the edited fields | Returns to the detail page with a success message |
| Cancel | **Cancel** | Leaves without saving | Returns to the previous page |
| Back | **Back to Products** | Returns to the list | Opens the Products list |
| View stocks | **View all stocks** | Opens the full stock list | Opens **Inventory** → **Stocks** |

## Rules and consequences

- A product name is required, must be unique inside the company, and can be at most 255
  characters.
- The product type is required: Physical, Digital, or Service based.
- The category decides which extra fields appear under **Properties**.
- **Tax** is optional. Leaving it at “Use company default” applies the company default
  tax at checkout. When the company has no tax code at all, the detail page shows
  **No tax**.
- Tax is applied at checkout, not stored in the product price.
- The **Stocks of this product** table is read-only. Stock quantities are changed from
  the Inventory console or the stock screens, not here.
- The status can be changed on the edit page.
- Products cannot be deleted from this page.
- The product code is not editable from this page; the Code column stays empty for
  products created here.

## If something goes wrong

**“Name has already been taken.”**
Another product in the company already uses that name.

**“Tax codes could not be loaded. The company default will apply.”**
The tax list did not load, so the product will use the default. Reload the page before
saving if you need a specific tax code.

**The tax code is not in the list.**
The list shows the company's available tax codes. Create or reactivate the code in
**Tax** → **Tax Codes**, then reload this page.

**“Failed to load products.”**
The list did not load. Reload the page. If it keeps failing, open **System** → **Help
Center**.

**“Failed to load product.”** or **“Product not found.”**
The product may have been removed, or the page did not load. Go back to
**Catalog** → **Products** and open it again.

**The price is missing.**
A selling price cannot be set from the product form yet. See **Not available yet**.

## Why can't I see it?

The page needs permission to read products. If the item is missing from your sidebar,
your role does not include it. Ask the company owner to check your role on the
Permissions page. **Add** and the edit pencil need separate create and update
permissions.

## Mobile

Products is not part of the mobile app. Cashiers work with products through the POS
console, not through this page.

## Related pages

- [Brands](brands.md) — the brand records.
- [Services](services.md) — the billable services catalog.
- **Inventory** → **Stocks** — stock quantities per warehouse.
- **Tax** → **Tax Codes** — the tax codes offered on the product form.

## Not available yet

- Setting a selling price on the product form. The form has no price field.
- Assigning a brand to a product.
- Setting or editing the product code.
- Assigning a product to a branch.
- Deleting a product.
- A mobile view of the product catalog outside the POS.
