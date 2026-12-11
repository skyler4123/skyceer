---
id: platform-categories
title: Categories
kind: sidebar
group: Platform
sidebar_item: Categories
mobile: web-only
audience: [employee]
permissions: permission-based
depth: quick
related: [platform-property-mappings, platform-table-configs, catalog-products, concept-dynamic-specialization, task-create-a-specialized-kind]
last_verified: 2026-12-11
---

# Categories

## What is this page for?

A category groups records of one kind — products, customers, employees, branches, and so
on — and decides which custom fields that group uses. Most screens in the product filter
by category, which is why the first filter on many pages is a category select.

## Where do I find it?

Open **Platform** → **Categories** in the sidebar.

The page is web-only. It is available to anyone whose role includes reading categories;
creating and editing need the matching create and update permissions.

## What do I see?

A filter bar with a **Resource** select and a search.

Below it, a table with **Name**, **Resource**, **Description**, and **Actions**.

- The category name links to its detail page.
- The edit pencil sits at the end of each row.
- Page controls at the bottom move between pages.

The category detail page shows **Name**, **Resource Name**, **Description**, and a
**Property Fields** section listing the custom fields defined for it, with **Edit
Category**.

## Buttons and destinations

| Control | Exact label | What it does | Destination |
|---|---|---|---|
| Add category | **Add** | Opens the form for a new category | Opens a separate form page |
| Row name | the category name | Opens the category detail page | Opens the category detail page |
| Edit | pencil icon or **Edit Category** | Opens the edit form | Opens a separate edit page |
| Save new category | **Save Category** | Creates the category | Returns to the detail page with a success message |
| Save changes | **Save Changes** | Saves the name and description | Returns to the detail page with a success message |
| Cancel | **Cancel** | Leaves without saving | Returns to the previous page |
| Back | **Back to Categories** | Returns to the list | Opens the Categories list |

## Rules and consequences

- When the category's fields include sensitive ones, the category pages show a "Sensitive fields are protected" notice explaining the protection. When none are labelled sensitive on a people category, they instead remind you that fields are treated as not personal data by default.

- A category needs a name.
- The **resource** fixes what the category groups: products, customers, employees,
  branches, warehouses, and similar. It cannot be changed after creation.
- Custom fields are not edited here. They are defined in **Platform** → **Dynamic
  Properties** for the category, and the category detail page lists them read-only.
- Creating a category creates a specialized kind of its base record — for
  example a Student category on customers makes students, with their own
  fields, without a new screen. Pick the base record carefully: it cannot
  be changed after creation.
- Lists, table layouts, and filters use the category, so renaming a category updates every
  screen that shows it.
- Categories cannot be deleted from this page.

## If something goes wrong

**The form will not submit and the name field is highlighted.**
A category name is required.

**A category is missing from a filter.**
The filter only lists categories for its own resource. Check the **Resource** on the
category.

**A custom field is missing from the category.**
Fields are defined in **Platform** → **Dynamic Properties**. Open the property mapping for
this category and add the field there.

**“Failed to load categories.”** or **“Category not found.”**
The page did not load, or the category was removed. Reload and try again.

## Why can't I see it?

The page needs permission to read categories. If the item is missing from your sidebar,
your role does not include it. Ask the company owner to check your role on the
Permissions page.

## Mobile

Categories is not part of the mobile app. Open the product in a desktop browser.

## Related pages

- [Dynamic Properties](property-mappings.md) — the custom fields a category uses.
- [Dynamic Tables](table-configs.md) — the columns and filters built for a category.
- [Products](../catalog/products.md) — one of the resources categories group.
- [Specialized kinds of records](../../concepts/dynamic-specialization.md) — how a category turns a base record into a new kind.
- [Create a specialized kind of record](../../tasks/create-a-specialized-kind.md) — the step-by-step recipe.

## Not available yet

- Deleting a category.
- Reordering categories.
- Duplicating a category with its fields.
