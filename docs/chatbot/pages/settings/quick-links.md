---
id: settings-quick-links
title: Quick Links
kind: sidebar
group: Settings
sidebar_item: Quick Links
mobile: web-only
audience: [employee]
permissions: permission-based
depth: quick
related: [settings-company, general-dashboard, organization-branches]
last_verified: 2026-12-05
---

# Quick Links

## What is this page for?

Quick Links are shortcut links that the company adds to its own sidebar. They appear as
one or more groups between **Operations** and **My Profile**, and every employee sees
them — they are shared navigation, not personal bookmarks.

Use this page to name the groups, add links, and remove the ones the company no longer
needs.

## Where do I find it?

Open **Settings** → **Quick Links** in the sidebar.

The page is web-only. Anyone with permission to read company settings can open it, but
**only the company owner can save**.

## What do I see?

A card headed **Company Quick Links** with the note “Shared with everyone in this
company”.

Each group is a bordered block with:

- **Group name** and a trash button whose title is **Delete group**.
- One row per link with **Item name**, **Item URL**, and a trash button titled
  **Delete item**.
- An **Add Sidebar Item** button.

At the bottom, **Add Group** on the left and **Save Changes** on the right.

With no groups yet, the card shows “No Quick Links groups yet”. If the company has no
sidebar configuration at all, the page shows “Dynamic sidebar is not configured for this
company yet.” instead of the form.

## Buttons and destinations

| Control | Exact label | What it does | Destination |
|---|---|---|---|
| Page help | info icon | Opens the help panel for this page | Opens a panel; no page change |
| Add group | **Add Group** | Adds an empty group to the form | Updates the form in place |
| Add link | **Add Sidebar Item** | Adds an empty name and URL row to that group | Updates the form in place |
| Delete link | trash icon, title **Delete item** | Removes the row from the form | Updates the form in place |
| Delete group | trash icon, title **Delete group** | Removes the group and its links from the form | Updates the form in place |
| Save | **Save Changes** | Saves every change on the page | Reloads the app and shows a success message |

## Rules and consequences

- **Nothing is saved until Save Changes is pressed.** Adding and deleting rows only
  changes the form, not the sidebar.
- Saving changes the sidebar for everyone in the company, so the app clears its cached
  settings and reloads after a successful save.
- A link's URL is a path inside the product, starting with `/companies/`. Links whose
  address starts with `javascript:` are ignored by the sidebar.
- Groups appear in the order they are listed here, after Operations.
- Deleting a group removes it for every employee once saved. It does not delete any data
  the link pointed at.
- A group with no name or a link with no name is still rendered as an empty row; fill
  both fields before saving.

## If something goes wrong

**“You are not authorized to perform this action.”**
You can view Quick Links but you are not the company owner, so the save was refused.
Ask the owner to make the change.

**“Failed to update dynamic sidebar.”**
The save did not complete and the sidebar is unchanged. Reload the page, re-enter the
changes, and save again.

**“Failed to load settings.”**
The page did not load. Reload it.

**“Dynamic sidebar is not configured for this company yet.”**
This company has no sidebar configuration to edit, and this page cannot create one.
Open **System** → **Help Center**.

**A link is missing from the sidebar after saving.**
Check that its URL starts with `/companies/`. A `javascript:` link, or one with no
address, is not rendered.

**A group appears in an unexpected place.**
Quick Links groups always sit after Operations and before My Profile; they cannot be
moved to another part of the sidebar.

## Why can't I see it?

The page needs permission to read company settings. Saving needs the company owner. If
the item is missing from your sidebar, your role does not include it.

## Mobile

Quick Links are not shown in the mobile app. Open the product in a desktop browser to
edit them.

## Related pages

- [Company](company.md) — the company profile.
- **General** → **Dashboard** — the company dashboard.

## Not available yet

- Reordering groups or links; they follow the order shown here.
- Nested groups or sub-links.
- Per-role or per-employee Quick Links; every group is shared.
- Creating the sidebar configuration when the company has none.
