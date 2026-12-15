---
id: sales-customer-profiles
title: Customer Profiles
kind: sidebar
group: Sales
sidebar_item: Customer Profiles
mobile: web-only
audience: [employee]
permissions: permission-based
depth: quick
related: [sales-customer-subprofiles, sales-customers, sales-orders, concept-dynamic-specialization, task-create-a-specialized-kind]
last_verified: 2026-12-11
---

# Customer Profiles

## What is this page for?

A customer profile is an extra record attached to a customer, used when one customer
needs a second layer of details — a second persona, a membership history, a contract
file. It keeps those details out of the customer record and lets each profile have its
own category and custom fields.

A profile belongs to exactly one customer. Subprofiles belong to a profile, one level
deeper.

## Where do I find it?

Open **Sales** → **Customer Profiles** in the sidebar.

The page is web-only. It is available to anyone whose role includes reading customer
profiles; creating and editing need the matching create and update permissions.

## What do I see?

A filter bar with a **Category** select and a **Search** button.

Below it, a table. The columns come from the Dynamic Tables configuration for this page;
by default they are **Customer Profile Name**, **Code**, and **Status**, and **Category**
is inserted after the name.

- The profile name links to its detail page.
- The edit pencil sits at the end of each row.
- Page controls at the bottom move between pages.

The detail page shows the code badge, **Type**, **Status**, **Category**, **Phone**,
**Email**, and any category-specific fields under **Properties**.

## Buttons and destinations

| Control | Exact label | What it does | Destination |
|---|---|---|---|
| Add profile | **Add** | Opens the form for a new profile | Opens a separate form page |
| Row name | the profile name | Opens the profile detail page | Opens the profile detail page |
| Edit | pencil icon or **Edit Customer Profile** | Opens the edit form | Opens a separate edit page |
| Save new profile | **Save Customer Profile** | Creates the profile | Returns to the detail page with a success message |
| Save changes | **Save Changes** | Saves the edited fields | Returns to the detail page with a success message |
| Cancel | **Cancel** | Leaves without saving | Returns to the previous page |
| Back | **Back to Customer Profiles** | Returns to the list | Opens the Customer Profiles list |

## Rules and consequences

- Sensitive category fields are protected: the list shows a "Sensitive fields are protected" notice, sensitive columns start hidden, values are masked except for the owner, platform staff, and the person themselves, and search/filters skip sensitive-labelled values. Fields with no sensitive label search normally.

- A profile name is required, must be unique for its customer, and can be at most 255
  characters.
- The code must be unique inside the company when you use one.
- The business type is required.
- A profile belongs to exactly one customer.
- The category decides which extra fields appear under **Properties**.
- Profiles cannot be deleted from this page.

## If something goes wrong

**The form will not submit and the name field is highlighted.**
A profile name is required.

**“Name has already been taken.”**
That customer already has a profile with this name.

**“Code has already been taken.”**
Another record in the company uses this code. Leave it empty or choose another.

**“Failed to load customer_profiles.”**
The list did not load. Reload the page. If it keeps failing, open **System** → **Help
Center**.

**“Failed to load customer_profile.”** or **“Customer Profile not found.”**
The profile was removed, or the page did not load. Go back to the list and open it again.

## Why can't I see it?

The page needs permission to read customer profiles. If the item is missing from your
sidebar, your role does not include it. Ask the company owner to check your role on the
Permissions page.

## Mobile

Customer Profiles is not part of the mobile app. Open the product in a desktop browser.

## Related pages

- [Customer Subprofiles](customer-subprofiles.md) — the level below a profile.
- [Customers](customers.md) — the person or business a profile belongs to.
- [Orders](orders.md) — what that customer bought.

## Not available yet

- Deleting a profile from this page.
- Creating profiles from the customer detail page.
- A combined view of one customer with all of its profiles.
