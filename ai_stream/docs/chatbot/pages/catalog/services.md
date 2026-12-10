---
id: catalog-services
title: Services
kind: sidebar
group: Catalog
sidebar_item: Services
mobile: web-only
audience: [employee]
permissions: permission-based
depth: quick
related: [catalog-products, catalog-brands, tax-codes]
last_verified: 2026-12-05
---

# Services

## What is this page for?

Services are the billable work the company sells without holding stock: a
consultation, a treatment, a repair, a session. Each service belongs to a category and
can carry its own tax code, so it can be sold and taxed like a product.

## Where do I find it?

Open **Catalog** → **Services** in the sidebar.

The page is web-only. It is available to anyone whose role includes reading services;
creating and editing need the matching create and update permissions.

## What do I see?

A filter bar with a **Category** select, a **Branch** select starting at “All
Branches”, and a **Search** button.

Below it, a table. The columns come from the Dynamic Tables configuration for this
page; by default they are **Service Name**, **Code**, and **Status**, and **Category**
is inserted after the name.

- The service name links to its detail page. An unnamed service shows “Unnamed
  Service”.
- The edit pencil sits at the end of each row.
- Page controls at the bottom move between pages.

The service detail page shows the code badge, **Type**, **Status**, **Category**,
**Tax**, and any category-specific fields under **Properties**.

## Buttons and destinations

| Control | Exact label | What it does | Destination |
|---|---|---|---|
| Add service | **Add** | Opens the form for a new service | Opens a separate form page |
| Row name | the service name | Opens the service detail page | Opens the service detail page |
| Edit | pencil icon or **Edit Service** | Opens the edit form | Opens a separate edit page |
| Save new service | **Save Service** | Creates the service | Returns to the detail page with a success message |
| Save changes | **Save Changes** | Saves the edited fields | Returns to the detail page with a success message |
| Cancel | **Cancel** | Leaves without saving | Returns to the previous page |
| Back | **Back to Services** | Returns to the list | Opens the Services list |

## Rules and consequences

- A service name is required, must be unique inside the company, and can be at most 255
  characters.
- The business type is required: **B2b** or **B2c** — business-to-business or
  business-to-consumer.
- The code is optional. When you type one, it appears on the detail page and in the
  list.
- **Tax** works like products: leaving it at “Use company default” applies the company
  default at checkout, and **No tax** appears on the detail page when the company has
  no tax code at all.
- The category decides which extra fields appear under **Properties**.
- The status can be changed on the edit page.
- Services hold no stock. Stock screens do not list them.
- Services cannot be deleted from this page.

## If something goes wrong

**The form will not submit and the name field is highlighted.**
A service name is required.

**“Name has already been taken.”**
Another service in the company already uses that name.

**“Tax codes could not be loaded. The company default will apply.”**
The tax list did not load, so the service will use the default. Reload the page before
saving if you need a specific tax code.

**“Failed to load services.”**
The list did not load. Reload the page. If it keeps failing, open **System** → **Help
Center**.

**“Failed to load service.”** or **“Service not found.”**
The service may have been removed, or the page did not load. Go back to
**Catalog** → **Services** and open it again.

**The price is missing.**
A selling price cannot be set from the service form yet. See **Not available yet**.

## Why can't I see it?

The page needs permission to read services. If the item is missing from your sidebar,
your role does not include it. Ask the company owner to check your role on the
Permissions page. **Add** and the edit pencil need separate create and update
permissions.

## Mobile

Services is not part of the mobile app. Open the product in a desktop browser.

## Related pages

- [Products](products.md) — the items that hold stock and sell through the POS.
- [Brands](brands.md) — the brand records.
- **Tax** → **Tax Codes** — the tax codes offered on the service form.

## Not available yet

- Setting a selling price on the service form. The form has no price field.
- Assigning a service to a branch. The list has a Branch filter, but the form does not
  set one.
- Deleting a service.
- Scheduling a service or attaching it to an employee.
