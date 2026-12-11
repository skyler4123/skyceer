---
id: platform-property-mappings
title: Dynamic Properties
kind: sidebar
group: Platform
sidebar_item: Dynamic Properties
mobile: web-only
audience: [employee]
permissions: permission-based
depth: quick
related: [platform-categories, platform-table-configs, catalog-products, concept-dynamic-specialization, task-create-a-specialized-kind]
last_verified: 2026-12-11
---

# Dynamic Properties

## What is this page for?

A category can carry extra fields beyond the standard columns — a size for clothing, a
skin type for a clinic, a floor for a building. This page defines those fields for one
category: their display names, their types, and their choices.

You pick what the data **means** (text, number, decimal, yes/no, date, choice list); the
product assigns the storage slot behind the scenes, so no one has to manage column names.

## Where do I find it?

Open **Platform** → **Dynamic Properties** in the sidebar.

The page is web-only. It is available to anyone whose role includes reading property
mappings; creating and editing need the matching create and update permissions.

## What do I see?

A table of mappings with **Name**, **Category**, **Property Mapping**, **Description**,
and **Actions**, with an **All Categories** select and a search.

The detail page shows the mapping and lets you edit the fields. The editor contains:

- **Display Name** and **Type** for each property.
- **Personal data** labelling in each property's settings: **Not personal data**,
  **Personal data (basic)**, or **Sensitive personal data**, plus an optional **Purpose**.
- **Choices** for a choice list, with a number stored and a label shown, plus a default
  choice.
- **Advanced** — display-only columns that are not stored on records and not searchable.
- **Computed columns** — values calculated by the product; they are added or hidden in
  **Dynamic Tables**.
- **Save Changes**, which applies property, setup, and extra-column changes together.

Creating a mapping asks only for **Name**, **Category**, **Resource**, and
**Description**. Properties are added afterwards in the editor.

## Buttons and destinations

| Control | Exact label | What it does | Destination |
|---|---|---|---|
| Add mapping | **Add** | Opens the form for a new mapping | Opens a separate form page |
| Row name | the mapping name | Opens the mapping detail page | Opens the mapping detail page |
| Edit | **Edit Property Mapping** | Opens the property editor | Opens the editor |
| Add property | **Add Property** | Adds a field with a chosen type and name | Updates the editor in place |
| Add choice | **Add option** | Adds another value to a choice list | Updates the editor in place |
| Add advanced column | **Add Extra Column** | Adds a display-only column | Updates the editor in place |
| Save | **Save Changes** | Applies every pending change | Saves and returns |

## Rules and consequences

- The Personal data select lists what each option means under the select, and its label has a tooltip explaining the privacy choices.

- When adding a property, a hint suggests labelling bank, health, ID, or salary fields Sensitive in its Configure panel.

- The editor shows a "Sensitive fields are protected" notice when the mapping has sensitive fields (labelled sensitive, or unlabelled on employee and customer records).

- A property uses one typed storage slot, and the slot name stays hidden. Users only see
  the display name and the type.
- The type cannot be changed after the property is saved. Remove the property and add a
  new one with the new type.
- A choice list needs at least one choice, and the default choice must match one of them.
- A decimal property allows 0 to 4 decimal places.
- There is a fixed number of slots per type. When they run out, the editor says the slots
  are in use and no more properties of that type can be added.
- **Advanced** columns are display-only: they are not stored on records and are not
  searchable.
- **Nothing is saved until Save Changes.** Adding, removing, and renaming only change the
  form.
- Removing a property hides it from the form; existing records keep their stored values.
- Label a field **Sensitive personal data** when it stores things like bank details, health
  information, identity numbers, or salary. Unlabelled fields on employee and customer
  records are treated as sensitive. Sensitive fields start hidden in dynamic tables and
  their values are masked in employee and customer lists and details, except for the
  company owner and the person the record belongs to.
- To protect a field: open its **Configure** panel, set **Personal data** to the right
  class, add a short **Purpose**, and choose **Save Changes**. Sensitive fields are then
  hidden from tables by default, masked for most people, and kept out of search.

## If something goes wrong

**“All property slots are in use.”**
Every slot of that type is taken. Remove a property you no longer need, or create a new
category mapping for a fresh set of slots.

**“Every choice list needs at least one choice.”**
Add at least one option before saving.

**“Default choice must match one of the choices.”**
Pick the default from the options you defined, or clear it.

**“Decimal places must be a whole number between 0 and 4.”**
Use a whole number from 0 to 4.

**“At least one choice is required.”**
The choice list is empty. Add an option.

**A field is missing on a form.**
Check that its mapping belongs to the right category and that the property is saved.

**“Failed to load property mappings.”** or **“Property Mapping not found.”**
The page did not load, or the mapping was removed. Reload and try again.

## Why can't I see it?

The page needs permission to read property mappings. If the item is missing from your
sidebar, your role does not include it. Ask the company owner to check your role on the
Permissions page.

## Mobile

Dynamic Properties is not part of the mobile app. Open the product in a desktop browser.

## Related pages

- [Categories](categories.md) — what a mapping belongs to.
- [Dynamic Tables](table-configs.md) — where computed columns are shown or hidden.
- [Products](../catalog/products.md) — one resource that uses properties.

## Not available yet

- Changing a property's type after saving.
- Copying properties from one category to another.
- Reordering properties on the form.
