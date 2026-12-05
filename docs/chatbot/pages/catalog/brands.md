---
id: catalog-brands
title: Brands
kind: sidebar
group: Catalog
sidebar_item: Brands
mobile: web-only
audience: [employee]
permissions: permission-based
depth: quick
related: [catalog-products, catalog-services]
last_verified: 2026-12-05
---

# Brands

## What is this page for?

A brand is the maker or owner of the products you sell: a manufacturer, a retailer, a
service provider, or a technology vendor. Brands hold contact details and a category, so
the catalog can be grouped and filtered by supplier.

## Where do I find it?

Open **Catalog** → **Brands** in the sidebar.

The page is web-only. It is available to anyone whose role includes reading brands;
creating and editing need the matching create and update permissions.

## What do I see?

A filter bar with a **Category** select and a **Search** button.

Below it, a table. The columns come from the Dynamic Tables configuration for this
page; by default they are **Brand Name**, **Code**, and **Status**, and **Category** is
inserted after the name.

- The brand name links to its detail page. An unnamed brand shows “Unnamed Brand”.
- The edit pencil sits at the end of each row.
- Page controls at the bottom move between pages.

The brand detail page shows the code badge, **Type**, **Status**, **Category**,
**Phone**, **Email**, and any category-specific fields under **Properties**.

## Buttons and destinations

| Control | Exact label | What it does | Destination |
|---|---|---|---|
| Add brand | **Add** | Opens the form for a new brand | Opens a separate form page |
| Row name | the brand name | Opens the brand detail page | Opens the brand detail page |
| Edit | pencil icon or **Edit Brand** | Opens the edit form | Opens a separate edit page |
| Save new brand | **Save Brand** | Creates the brand and its code | Returns to the detail page with a success message |
| Save changes | **Save Changes** | Saves the edited fields | Returns to the detail page with a success message |
| Cancel | **Cancel** | Leaves without saving | Returns to the previous page |
| Back | **Back to Brands** | Returns to the list | Opens the Brands list |

## Rules and consequences

- A brand name is required, must be unique inside the company, and can be at most 255
  characters.
- The business type is required: Manufacturer, Retailer, Service provider, or
  Technology.
- A code is generated automatically when the brand is created, in the form
  `BR-` followed by eight characters. The form does not let you type a code, and the
  code is not edited later.
- The description can be at most 5,000 characters.
- The category decides which extra fields appear under **Properties**.
- Brands cannot be deleted from this page.
- A brand cannot be attached to a product yet. The product form has no brand field, so
  the brand list stands on its own.

## If something goes wrong

**The form will not submit and the name field is highlighted.**
A brand name is required.

**“Name has already been taken.”**
Another brand in the company already uses that name.

**“Code has already been taken.”**
Rare, because the code is generated. Reload the page and save again; a new code is
created. If it repeats, open **System** → **Help Center**.

**“Failed to load brands.”**
The list did not load. Reload the page. If it keeps failing, open **System** → **Help
Center**.

**“Failed to load brand.”** or **“Brand not found.”**
The brand may have been removed, or the page did not load. Go back to
**Catalog** → **Brands** and open it again.

**A product has no brand.**
Assigning a brand to a product is not available in the product form yet.

## Why can't I see it?

The page needs permission to read brands. If the item is missing from your sidebar, your
role does not include it. Ask the company owner to check your role on the Permissions
page. **Add** and the edit pencil need separate create and update permissions.

## Mobile

Brands is not part of the mobile app. Open the product in a desktop browser.

## Related pages

- [Products](products.md) — the items sold.
- [Services](services.md) — the billable services catalog.

## Not available yet

- Attaching a brand to a product.
- Editing the brand code.
- Deleting a brand.
- A brands filter on the product list.
