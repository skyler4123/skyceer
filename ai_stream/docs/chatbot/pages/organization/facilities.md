---
id: organization-facilities
title: Facilities
kind: sidebar
group: Organization
sidebar_item: Facilities
mobile: web-only
audience: [employee]
permissions: permission-based
depth: quick
related: [organization-branches, organization-performance]
last_verified: 2026-12-05
---

# Facilities

## What is this page for?

A facility is a room or area inside a branch: a retail floor, a treatment room, a
meeting room, a court. The Booking console reserves facilities, so this page is where
the spaces that can be booked are defined.

## Where do I find it?

Open **Organization** → **Facilities** in the sidebar.

The page is web-only. It is available to anyone whose role includes reading facilities;
creating and editing need the matching create and update permissions.

## What do I see?

A filter bar with a **Category** select, a **Branch** select starting at “All
Branches”, and a **Search** button.

Below it, a table. The columns come from the Dynamic Tables configuration for this
page; by default they are **Facility Name**, **Code**, **Type**, and **Status**, and
**Category** is inserted after the name.

- The facility name links to its detail page. An unnamed facility shows “Unnamed
  Facility”.
- The edit pencil sits at the end of each row.
- Page controls at the bottom move between pages.

The detail page shows the code badge, **Type**, **Status**, **Category**, **Branch**,
**Phone**, **Email**, and any category-specific fields under **Properties**.

## Buttons and destinations

| Control | Exact label | What it does | Destination |
|---|---|---|---|
| Add facility | **Add** | Opens the form for a new facility | Opens a separate form page |
| Row name | the facility name | Opens the facility detail page | Opens the facility detail page |
| Edit | pencil icon or **Edit Facility** | Opens the edit form | Opens a separate edit page |
| Save new facility | **Save Facility** | Creates the facility | Returns to the detail page with a success message |
| Save changes | **Save Changes** | Saves the edited fields | Returns to the detail page with a success message |
| Cancel | **Cancel** | Leaves without saving | Returns to the previous page |
| Back | **Back to Facilities** | Returns to the list | Opens the Facilities list |

## Rules and consequences

- A facility name is required, must be unique inside the company, and can be at most
  255 characters.
- The business type is required.
- The branch is optional. A facility with no branch is offered in every branch's
  Booking console; a facility assigned to a branch is offered only there.
- The category decides which extra fields appear under **Properties**.
- Facilities cannot be deleted from this page.

## If something goes wrong

**The form will not submit and the name field is highlighted.**
A facility name is required.

**“Name has already been taken.”**
Another facility in the company already uses that name.

**A facility is missing from the Booking console.**
The console lists facilities for the branch you are working in, plus facilities with no
branch, ordered by name, up to 100. A facility assigned to another branch is not
listed, and beyond the first 100 names the rest are not shown. Check the **Branch** on
the facility detail page.

**“Failed to load facilities.”**
The list did not load. Reload the page. If it keeps failing, open **System** → **Help
Center**.

**“Failed to load facility.”** or **“Facility not found.”**
The facility may have been removed, or the page did not load. Go back to
**Organization** → **Facilities** and open it again.

## Why can't I see it?

The page needs permission to read facilities. If the item is missing from your sidebar,
your role does not include it. Ask the company owner to check your role on the
Permissions page. **Add** and the edit pencil need separate create and update
permissions.

## Mobile

Facilities is not part of the mobile app. Open the product in a desktop browser.

## Related pages

- [Branches](branches.md) — the locations facilities belong to.
- [Performance](performance.md) — the KPI page, a separate read-only report.

## Not available yet

- Deleting a facility.
- Setting opening hours, capacity, or a bookable time window on the facility form.
- Creating facilities from the mobile app.
