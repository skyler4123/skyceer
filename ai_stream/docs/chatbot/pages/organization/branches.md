---
id: organization-branches
title: Branches
kind: sidebar
group: Organization
sidebar_item: Branches
mobile: web-only
audience: [employee]
permissions: permission-based
depth: quick
related: [organization-departments, organization-employees, organization-facilities, platform-payment-methods]
last_verified: 2026-12-22
---

# Branches

## What is this page for?

A branch is a selling location: a shop, a counter, a clinic desk, or a hotel front
desk. Branches hold the people who work there, the payment methods they accept, and
the facilities they contain. The branch-scoped working consoles run against a branch.

Use this page to create a branch, keep its contact details current, and choose which
payment methods it accepts.

## Where do I find it?

Open **Organization** → **Branches** in the sidebar.

The page is web-only. It is available to anyone whose role includes reading branches;
creating and editing need the matching create and update permissions.

## What do I see?

A filter bar with a **Category** select and a **Search** button.

Below it, a table. The columns come from the Dynamic Tables configuration for this
page; by default they are **Branch Name**, **Code**, and **Status**, and **Category**
is inserted after the name.

- The branch name links to its detail page. An unnamed branch shows “Unnamed Branch”.
- The edit pencil sits at the end of each row.
- Page controls at the bottom move between pages.

The branch detail page shows the code badge, **Type**, **Status**, **Category**,
**Phone**, **Email**, the address, and any category-specific fields under
**Properties**. A **Payment Methods** button opens the per-branch payment settings.

## Buttons and destinations

| Control | Exact label | What it does | Destination |
|---|---|---|---|
| Add branch | **Add** | Opens the form for a new branch | Opens a separate form page |
| Row name | the branch name | Opens the branch detail page | Opens the branch detail page |
| Edit | pencil icon | Opens the edit form | Opens a separate edit page |
| Save new branch | **Save Branch** | Creates the branch | Returns to the branch detail page with a success message |
| Save changes | **Save Changes** | Saves the edited fields | Returns to the branch detail page with a success message |
| Cancel edit | **Cancel** | Leaves without saving | Returns to the branch detail page |
| Back | **Back to Branches** | Returns to the list | Opens the Branches list |
| Payment methods | **Payment Methods** | Opens the branch's payment method switches | Opens a dialog; no page change |
| Payment switch | each payment method switch | Turns that method on or off for this branch | Saves immediately, reloads the page, and shows a message |
| Close dialog | **Close** | Closes the payment methods dialog | Closes the dialog |

## Rules and consequences

- A branch name is required, must be unique inside the company, and can be at most
  255 characters.
- The business type is required. The description can be at most 5,000 characters.
- The category decides which extra fields appear under **Properties**.
- Payment methods are switched per branch. A method that is turned off for the whole
  company cannot be turned on for a branch: the switch is disabled and says “Enable at
  company level first”.
- When a method such as **External QR** is enabled for the company, existing branches gain
  its switch already on; switch it off here to stop accepting it at that branch.
- A payment switch saves immediately and reloads the page. There is no Save button in
  that dialog.
- Branches cannot be deleted from this page.
- New branches receive appointments for the branch-scoped consoles, so a new location
  can start working without extra setup.

## If something goes wrong

**“Name can't be blank.”**
Enter a branch name before saving.

**“Name has already been taken.”**
Another branch in the company already uses that name.

**“Failed to load branches.”**
The list did not load. Reload the page. If it keeps failing, open **System** → **Help
Center**.

**“Failed to load branch.”** or **“Branch not found.”**
The branch may have been removed, or the page did not load. Go back to
**Organization** → **Branches** and open it again.

**“Failed to load payment methods.”**
The payment dialog did not load. Close it and reopen it.

**“Failed to update payment method.”**
The switch did not save and has been put back. Try again; if it keeps failing, open
**System** → **Help Center**.

## Why can't I see it?

The page needs permission to read branches. If the item is missing from your sidebar,
your role does not include it. Ask the company owner to check your role on the
Permissions page. The **Add** button and the edit pencil need separate create and
update permissions.

## Mobile

Branches is not part of the mobile app. Open the product in a desktop browser.

## Related pages

- [Departments](departments.md) — the units employees are grouped into.
- [Employees](employees.md) — the people assigned to a branch.
- [Facilities](facilities.md) — the rooms and areas inside a branch.
- **Platform** → **Payment Methods** — the company-level list that a branch switch
  depends on.

## Not available yet

- Deleting a branch.
- Creating a branch from the mobile app.
- Setting opening hours or a map location on the branch form.
