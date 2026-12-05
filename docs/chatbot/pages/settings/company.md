---
id: settings-company
title: Company
kind: sidebar
group: Settings
sidebar_item: Company
mobile: web-only
audience: [owner]
permissions: owner-only
depth: quick
related: [settings-quick-links, organization-branches, general-dashboard]
last_verified: 2026-12-05
---

# Company

## What is this page for?

This is the company profile: its name, description, and contact details, plus the
timezone, currency, and country the rest of the product uses for dates and money.

Use it to keep the company's public details current and to correct the timezone or
currency when they do not match the business.

## Where do I find it?

Open **Settings** → **Company** in the sidebar.

The page is web-only and **owner-only**.

## What do I see?

A profile card with the company name, its description, and a storefront icon where a
logo would sit. Below the name, a grid of rows:

- **Email**
- **Phone**
- **Website**
- **Timezone**
- **Currency**
- **Country**
- **Business Type**

Each row shows the value, or “N/A” when it is empty. An **Edit Company** button sits at
the bottom right.

The edit page has **Name**, **Description**, **Email**, **Phone**, **Website**,
**Timezone**, and **Currency** fields, with **Cancel** and **Save Changes**.

## Buttons and destinations

| Control | Exact label | What it does | Destination |
|---|---|---|---|
| Edit | **Edit Company** | Opens the company form | Opens a separate edit page |
| Save | **Save Changes** | Saves the company details | Returns to the company page with a success message |
| Cancel | **Cancel** | Leaves without saving | Returns to the company page |

## Rules and consequences

- Only the company owner can open this page or save it.
- The company name is required, must be unique for the account, and can be at most 255
  characters.
- The description can be at most 5,000 characters.
- **Timezone**, **Currency**, and **Country** drive how dates and money are displayed and
  how tax and reporting behave. Change them only when the business really moved or was
  set up wrongly.
- Country and business type are not editable on the form. They are fixed after the
  company is created.
- The logo cannot be changed on this page.

## If something goes wrong

**“You are not authorized to perform this action.”**
You are not the company owner. Ask the owner to make the change.

**“Name can't be blank.”**
Enter the company name before saving.

**“Name has already been taken.”**
Another company on the same account already uses that name.

**“Failed to load company.”** or **“Company not found.”**
The page did not load. Reload it. If it keeps failing, open **System** → **Help Center**.

**Times look wrong after changing the timezone.**
Existing records keep their stored times; the display uses the company clock. Reload the
page, and check a record's time against the new timezone.

## Why can't I see it?

The Company page is owner-only. If the item is missing from your sidebar, you are not
the company owner.

## Mobile

The Company page is not part of the mobile app. Open the product in a desktop browser.

## Related pages

- [Quick Links](quick-links.md) — the company-defined sidebar links.
- [Branches](../organization/branches.md) — the locations inside the company.
- **General** → **Dashboard** — the company dashboard.

## Not available yet

- Uploading or changing the company logo.
- Editing the country or business type after creation.
- Managing the company's branches or warehouses from this page.
