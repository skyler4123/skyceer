---
id: organization-employees
title: Employees
kind: sidebar
group: Organization
sidebar_item: Employees
mobile: web-only
audience: [employee]
permissions: permission-based
depth: quick
related: [organization-branches, organization-departments, organization-employee-groups, authorization-roles]
last_verified: 2026-12-05
---

# Employees

## What is this page for?

An employee is a person record inside the company: their name, employment type,
branch, category, departments, and the role they belong to. Employees also carry
attendance, shifts, and payroll; this page is where the person record is created and
kept up to date.

An employee is not the same as a login. A person can exist here without ever signing
in, and a login is shown read-only on the detail page when one is linked.

## Where do I find it?

Open **Organization** → **Employees** in the sidebar.

The page is web-only for editing. The same employee record backs the **Profile** tab in
the mobile app, where the person can see their own details.

It is available to anyone whose role includes reading employees; creating and editing
need the matching create and update permissions.

## What do I see?

A filter bar with a **Category** select, a **Branch** select starting at “All
Branches”, and a **Search** button.

Below it, a table. The columns come from the Dynamic Tables configuration for this
page; by default they are **Employee Name**, **Code**, **Type**, and **Status**, and
**Category** is inserted after the name.

- The employee name links to the detail page. An unnamed employee shows “Unnamed
  Employee”.
- The edit pencil sits at the end of each row.
- Page controls at the bottom move between pages.

The detail page shows the photo, code, employment type, **Work Email**, **Status**,
**Branch**, **Category**, **Departments**, and **Roles**. When the employee has a
linked login, a **User Account** section adds **Account Email**, **Account Name**,
**System Role**, **Account Phone**, and **Username**. Category-specific fields appear
under **Properties**.

## Buttons and destinations

| Control | Exact label | What it does | Destination |
|---|---|---|---|
| Add employee | **Add** | Opens the form for a new employee | Opens a separate form page |
| Row name | the employee name | Opens the employee detail page | Opens the employee detail page |
| Edit | pencil icon or **Edit Employee** | Opens the edit form | Opens a separate edit page |
| Save new employee | **Save Employee** | Creates the employee | Returns to the detail page with a success message |
| Save changes | **Save Changes** | Saves the edited fields | Returns to the detail page with a success message |
| Cancel | **Cancel** | Leaves without saving | Returns to the previous page |
| Back | **Back to Employees** | Returns to the list | Opens the Employees list |
| Change photo | tap or click the photo | Uploads a new profile photo | Saves in place; JPG or PNG up to 500KB |

## Rules and consequences

- A full name is required.
- The employment type is required: Full Time, Part Time, Contractor, or Intern. The
  owner type is not offered here.
- The status on the edit page is Draft, Pending, Active, or Inactive. Deactivating an
  employee changes their status and keeps their history; it does not delete their
  record and does not touch their login.
- The category decides which extra fields appear under **Properties**.
- Departments and roles are shown on the detail page. Both are read-only: neither is
  assigned from this page.
- A login can be linked to an employee, but the login is shown read-only here. Changing
  a login is not part of this page.
- Employees cannot be deleted from this page.

## If something goes wrong

**The form will not submit and the name field is highlighted.**
A full name is required. Enter one and save again.

**“Failed to load employees.”**
The list did not load. Reload the page. If it keeps failing, open **System** → **Help
Center**.

**“Failed to load employee.”** or **“Employee not found.”**
The employee may have been removed, or the page did not load. Go back to
**Organization** → **Employees** and open the record again.

**The new photo is rejected.**
Use a JPG or PNG file up to 500KB. Larger or other formats are refused.

**An employee cannot sign in.**
Sign-in belongs to the linked login, not to this record. Check the account with the
company owner; the Employees page does not change passwords.

## Why can't I see it?

The page needs permission to read employees. If the item is missing from your sidebar,
your role does not include it. Ask the company owner to check your role on the
Permissions page. **Add** and the edit pencil need separate create and update
permissions.

## Mobile

The **Profile** tab in the mobile app shows the signed-in employee's own record, with
the same identity and branch details. Editing is web-only. Payroll is opened from
Profile behind a password step.

## Related pages

- [Branches](branches.md) — where the employee works.
- [Departments](departments.md) — the units the employee belongs to.
- [Employee Groups](employee-groups.md) — the teams the employee is part of.
- [Roles](../authorization/roles.md) — the access profile shown on the record.

## Not available yet

- Assigning a role or a department to an employee. Both are shown read-only.
- Creating or inviting a login from this page.
- Deleting an employee.
- Editing an employee from the mobile app.
