---
id: organization-departments
title: Departments
kind: sidebar
group: Organization
sidebar_item: Departments
mobile: web-only
audience: [employee]
permissions: permission-based
depth: quick
related: [organization-employees, organization-employee-groups, organization-branches]
last_verified: 2026-12-05
---

# Departments

## What is this page for?

A department is the organisational unit that groups employees and roles — Sales,
Finance, Operations, and so on. It is a stable structure for the company, separate
from employee groups, which are more like teams or crews.

Use this page to create departments and keep their names, types, and contact details
current.

## Where do I find it?

Open **Organization** → **Departments** in the sidebar.

The page is web-only. It is available to anyone whose role includes reading
departments; creating and editing need the matching create and update permissions.

## What do I see?

A filter bar with a **Category** select and a **Search** button.

Below it, a table. The columns come from the Dynamic Tables configuration for this
page; by default they are **Department Name**, **Code**, and **Status**, and
**Category** is inserted after the name.

- The department name links to its detail page. An unnamed department shows “Unnamed
  Department”.
- The edit pencil sits at the end of each row.
- Page controls at the bottom move between pages.

The department detail page shows the code badge, **Type**, **Status**, **Category**,
**Email**, and any category-specific fields under **Properties**.

## Buttons and destinations

| Control | Exact label | What it does | Destination |
|---|---|---|---|
| Add department | **Add** | Opens the form for a new department | Opens a separate form page |
| Row name | the department name | Opens the department detail page | Opens the department detail page |
| Edit | pencil icon | Opens the edit form | Opens a separate edit page |
| Save new department | **Save Department** | Creates the department | Returns to the detail page with a success message |
| Save changes | **Save Changes** | Saves the edited fields | Returns to the detail page with a success message |
| Cancel edit | **Cancel** | Leaves without saving | Returns to the department detail page |
| Back | **Back to Departments** | Returns to the list | Opens the Departments list |

## Rules and consequences

- A department name is required.
- The business type is required. The choices describe the function, such as Sales,
  Finance, Operations, Human Resources, or Legal.
- The category decides which extra fields appear under **Properties**.
- A department can be linked to employees and to roles. An employee's detail page lists
  the departments they belong to.
- Assigning an employee or a role to a department is not available in the product yet.
- Departments cannot be deleted from this page.

## If something goes wrong

**The form will not submit and the name field is highlighted.**
A name is required. Enter one and save again.

**“Failed to load departments.”**
The list did not load. Reload the page. If it keeps failing, open **System** → **Help
Center**.

**“Failed to load department.”** or **“Department not found.”**
The department may have been removed, or the page did not load. Go back to
**Organization** → **Departments** and open it again.

## Why can't I see it?

The page needs permission to read departments. If the item is missing from your
sidebar, your role does not include it. Ask the company owner to check your role on the
Permissions page. **Add** and the edit pencil need separate create and update
permissions.

## Mobile

Departments is not part of the mobile app. Open the product in a desktop browser.

## Related pages

- [Employees](employees.md) — the people who belong to a department.
- [Employee Groups](employee-groups.md) — teams and crews, a different grouping.
- [Branches](branches.md) — the locations departments operate in.

## Not available yet

- Deleting a department.
- Assigning employees or roles to a department from this page.
- A list of the employees and roles linked to the department on its detail page.
- Department-level permissions set from this page.
