---
id: sales-customer-subprofiles
title: Customer Subprofiles
kind: sidebar
group: Sales
sidebar_item: Customer Subprofiles
mobile: web-only
audience: [employee]
permissions: permission-based
depth: quick
related: [sales-customer-profiles, sales-customers, sales-orders]
last_verified: 2026-12-11
---

# Customer Subprofiles

## What is this page for?

A customer subprofile is the third level of the customer detail structure: a customer
has profiles, and a profile has subprofiles. Use it when a profile needs its own smaller
records — separate cases, visits, or contracts under one history.

A subprofile always belongs to a parent profile, and through it to a customer.

## Where do I find it?

Open **Sales** → **Customer Subprofiles** in the sidebar.

The page is web-only. It is available to anyone whose role includes reading customer
subprofiles; creating and editing need the matching create and update permissions.

## What do I see?

A filter bar with a **Category** select and a **Search** button.

Below it, a table. The columns come from the Dynamic Tables configuration for this page;
by default they are **Customer Subprofile Name**, **Code**, and **Status**, and
**Category** is inserted after the name.

- The subprofile name links to its detail page.
- The edit pencil sits at the end of each row.
- Page controls at the bottom move between pages.

The detail page shows the code badge, **Type**, **Status**, **Category**, **Phone**,
**Email**, and any category-specific fields under **Properties**.

## Buttons and destinations

| Control | Exact label | What it does | Destination |
|---|---|---|---|
| Add subprofile | **Add** | Opens the form for a new subprofile | Opens a separate form page |
| Row name | the subprofile name | Opens the subprofile detail page | Opens the subprofile detail page |
| Edit | pencil icon or **Edit Customer Subprofile** | Opens the edit form | Opens a separate edit page |
| Save new subprofile | **Save Customer Subprofile** | Creates the subprofile | Returns to the detail page with a success message |
| Save changes | **Save Changes** | Saves the edited fields | Returns to the detail page with a success message |
| Cancel | **Cancel** | Leaves without saving | Returns to the previous page |
| Back | **Back to Customer Subprofiles** | Returns to the list | Opens the Customer Subprofiles list |

## Rules and consequences

- Sensitive category fields are protected: the list shows a "Sensitive fields are protected" notice, sensitive columns start hidden, values are masked except for the owner, platform staff, and the person themselves, and search/filters skip sensitive-labelled values. Fields with no sensitive label search normally.

- A subprofile name is required, must be unique under its parent profile, and can be at
  most 255 characters.
- The code must be unique inside the company when you use one.
- The business type is required.
- A subprofile belongs to a parent customer profile. The parent and the customer must
  match; the form checks this when you save.
- The category decides which extra fields appear under **Properties**.
- Subprofiles cannot be deleted from this page.

## If something goes wrong

**The form will not submit and the name field is highlighted.**
A subprofile name is required.

**“Name has already been taken.”**
That parent profile already has a subprofile with this name.

**“Code has already been taken.”**
Another record in the company uses this code. Leave it empty or choose another.

**The parent profile cannot be selected.**
Create the profile first in **Sales** → **Customer Profiles**, then come back and add the
subprofile under it.

**“Failed to load customer_subprofiles.”**
The list did not load. Reload the page. If it keeps failing, open **System** → **Help
Center**.

**“Failed to load customer_subprofile.”** or **“Customer Subprofile not found.”**
The subprofile was removed, or the page did not load. Go back to the list and open it
again.

## Why can't I see it?

The page needs permission to read customer subprofiles. If the item is missing from your
sidebar, your role does not include it. Ask the company owner to check your role on the
Permissions page.

## Mobile

Customer Subprofiles is not part of the mobile app. Open the product in a desktop browser.

## Related pages

- [Customer Profiles](customer-profiles.md) — the parent level.
- [Customers](customers.md) — the person or business at the root.
- [Orders](orders.md) — what that customer bought.

## Not available yet

- Deleting a subprofile from this page.
- Creating a subprofile from its parent profile's detail page.
- A combined view of a profile with all of its subprofiles.
