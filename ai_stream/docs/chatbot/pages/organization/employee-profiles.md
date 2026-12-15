---
id: organization-employee-profiles
title: Employee Profiles
kind: sidebar
group: Organization
sidebar_item: Employee Profiles
mobile: web-only
audience: [employee]
permissions: permission-based
depth: quick
related: [organization-employee-subprofiles, organization-employees, organization-employee-groups]
last_verified: 2026-12-11
---

# Employee Profiles

## What is this page for?

An employee profile is an extra record attached to an employee, used when one employee
needs a second layer of details — a clinical history, a certification record, a
persona. It keeps those details out of the employee record itself and lets you give
each profile its own category and custom fields.

A profile belongs to exactly one employee. Subprofiles belong to a profile, one level
deeper.

## Where do I find it?

Open **Organization** → **Employee Profiles** in the sidebar.

The page is web-only. It is available to anyone whose role includes reading employee
profiles; creating and editing need the matching create and update permissions.

## What do I see?

A filter bar with a **Category** select and a **Search** button.

Below it, a table. The columns come from the Dynamic Tables configuration for this
page; by default they are **Employee Profile Name**, **Code**, and **Status**, and
**Category** is inserted after the name.

- The profile name links to its detail page. An unnamed profile shows “Unnamed Employee
  Profile”.
- The edit pencil sits at the end of each row.
- Page controls at the bottom move between pages.

The detail page shows the code badge, **Type**, **Status**, **Category**, **Phone**,
**Email**, and any category-specific fields under **Properties**.

## Buttons and destinations

| Control | Exact label | What it does | Destination |
|---|---|---|---|
| Add profile | **Add** | Opens the form for a new profile | Opens a separate form page |
| Row name | the profile name | Opens the profile detail page | Opens the profile detail page |
| Edit | pencil icon or **Edit Employee Profile** | Opens the edit form | Opens a separate edit page |
| Save new profile | **Save Employee Profile** | Creates the profile | Returns to the detail page with a success message |
| Save changes | **Save Changes** | Saves the edited fields | Returns to the detail page with a success message |
| Cancel | **Cancel** | Leaves without saving | Returns to the previous page |
| Back | **Back to Employee Profiles** | Returns to the list | Opens the Employee Profiles list |

## Rules and consequences

- Sensitive category fields are protected: the list shows a "Sensitive fields are protected" notice, sensitive columns start hidden, values are masked except for the owner, platform staff, and the person themselves, and search/filters skip sensitive-labelled values. Fields with no sensitive label search normally.

- A profile name is required, must be unique for its employee, and can be at most 255
  characters.
- The code must be unique inside the company when you use one.
- The business type is required.
- A profile belongs to exactly one employee. Choosing a different employee moves it.
- The category decides which extra fields appear under **Properties**.
- Profiles cannot be deleted from this page.

## If something goes wrong

**The form will not submit and the name field is highlighted.**
A profile name is required.

**“Name has already been taken.”**
That employee already has a profile with this name.

**“Code has already been taken.”**
Another record in the company uses this code. Leave the code empty or use a different
one.

**“Failed to load employee_profiles.”**
The list did not load. Reload the page. If it keeps failing, open **System** → **Help
Center**.

**“Failed to load employee_profile.”** or **“Employee Profile not found.”**
The profile may have been removed, or the page did not load. Go back to
**Organization** → **Employee Profiles** and open it again.

## Why can't I see it?

The page needs permission to read employee profiles. If the item is missing from your
sidebar, your role does not include it. Ask the company owner to check your role on the
Permissions page. **Add** and the edit pencil need separate create and update
permissions.

## Mobile

Employee Profiles is not part of the mobile app. Open the product in a desktop browser.

## Related pages

- [Employee Subprofiles](employee-subprofiles.md) — the level below a profile.
- [Employees](employees.md) — the person a profile belongs to.
- [Employee Groups](employee-groups.md) — teams, a different grouping.

## Not available yet

- Deleting a profile from this page.
- Creating profiles from the employee detail page.
- A combined view that lists every profile and subprofile of one employee.
