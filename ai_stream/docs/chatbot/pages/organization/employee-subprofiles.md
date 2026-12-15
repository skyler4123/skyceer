---
id: organization-employee-subprofiles
title: Employee Subprofiles
kind: sidebar
group: Organization
sidebar_item: Employee Subprofiles
mobile: web-only
audience: [employee]
permissions: permission-based
depth: quick
related: [organization-employee-profiles, organization-employees, organization-employee-groups]
last_verified: 2026-12-11
---

# Employee Subprofiles

## What is this page for?

An employee subprofile is the third level of the employee detail structure: an
employee has profiles, and a profile has subprofiles. Use it when a profile needs its
own smaller records — separate visits, documents, or cases under one history.

A subprofile always belongs to a parent profile, and through it to an employee.

## Where do I find it?

Open **Organization** → **Employee Subprofiles** in the sidebar.

The page is web-only. It is available to anyone whose role includes reading employee
subprofiles; creating and editing need the matching create and update permissions.

## What do I see?

A filter bar with a **Category** select and a **Search** button.

Below it, a table. The columns come from the Dynamic Tables configuration for this
page; by default they are **Employee Subprofile Name**, **Code**, and **Status**, and
**Category** is inserted after the name.

- The subprofile name links to its detail page. An unnamed subprofile shows “Unnamed
  Employee Subprofile”.
- The edit pencil sits at the end of each row.
- Page controls at the bottom move between pages.

The detail page shows the code badge, **Type**, **Status**, **Category**, **Phone**,
**Email**, and any category-specific fields under **Properties**.

## Buttons and destinations

| Control | Exact label | What it does | Destination |
|---|---|---|---|
| Add subprofile | **Add** | Opens the form for a new subprofile | Opens a separate form page |
| Row name | the subprofile name | Opens the subprofile detail page | Opens the subprofile detail page |
| Edit | pencil icon or **Edit Employee Subprofile** | Opens the edit form | Opens a separate edit page |
| Save new subprofile | **Save Employee Subprofile** | Creates the subprofile | Returns to the detail page with a success message |
| Save changes | **Save Changes** | Saves the edited fields | Returns to the detail page with a success message |
| Cancel | **Cancel** | Leaves without saving | Returns to the previous page |
| Back | **Back to Employee Subprofiles** | Returns to the list | Opens the Employee Subprofiles list |

## Rules and consequences

- Sensitive category fields are protected: the list shows a "Sensitive fields are protected" notice, sensitive columns start hidden, values are masked except for the owner, platform staff, and the person themselves, and search/filters skip sensitive-labelled values. Fields with no sensitive label search normally.

- A subprofile name is required, must be unique under its parent profile, and can be at
  most 255 characters.
- The code must be unique inside the company when you use one.
- The business type is required.
- A subprofile belongs to a parent employee profile. The parent and the employee must
  match; the form checks this when you save.
- The category decides which extra fields appear under **Properties**.
- Subprofiles cannot be deleted from this page.

## If something goes wrong

**The form will not submit and the name field is highlighted.**
A subprofile name is required.

**“Name has already been taken.”**
That parent profile already has a subprofile with this name.

**“Code has already been taken.”**
Another record in the company uses this code. Leave the code empty or use a different
one.

**The parent profile cannot be selected.**
Create the profile first in **Organization** → **Employee Profiles**, then come back and
add the subprofile under it.

**“Failed to load employee_subprofiles.”**
The list did not load. Reload the page. If it keeps failing, open **System** → **Help
Center**.

**“Failed to load employee_subprofile.”** or **“Employee Subprofile not found.”**
The subprofile may have been removed, or the page did not load. Go back to
**Organization** → **Employee Subprofiles** and open it again.

## Why can't I see it?

The page needs permission to read employee subprofiles. If the item is missing from
your sidebar, your role does not include it. Ask the company owner to check your role on
the Permissions page. **Add** and the edit pencil need separate create and update
permissions.

## Mobile

Employee Subprofiles is not part of the mobile app. Open the product in a desktop
browser.

## Related pages

- [Employee Profiles](employee-profiles.md) — the parent level.
- [Employees](employees.md) — the person at the root of the structure.
- [Employee Groups](employee-groups.md) — teams, a different grouping.

## Not available yet

- Deleting a subprofile from this page.
- Creating a subprofile from its parent profile's detail page.
- A combined view that lists a profile with all of its subprofiles.
