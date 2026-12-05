---
id: organization-employee-groups
title: Employee Groups
kind: sidebar
group: Organization
sidebar_item: Employee Groups
mobile: web-only
audience: [employee]
permissions: permission-based
depth: quick
related: [organization-employees, organization-departments, organization-branches]
last_verified: 2026-12-05
---

# Employee Groups

## What is this page for?

An employee group is a team or crew — “Alpha Team”, “Night Shift”, “Front Desk”. It
collects employees who work together, names one of them as manager, and can be tied to
a branch.

Use it when a department is too broad and you need the actual working group.

## Where do I find it?

Open **Organization** → **Employee Groups** in the sidebar.

The page is web-only. It is available to anyone whose role includes reading employee
groups; creating and editing need the matching create and update permissions.

## What do I see?

A filter bar with a search field, a **Category** select, any dynamic filters, and a
**Search** button.

Below it, a table with **Name**, **Code**, **Branch**, **Manager**, and **Members**
(an employee count). The columns can be changed in the Dynamic Tables configuration
for this page.

- The group name links to its detail page. An unnamed group shows “Unnamed Employee
  Group”.
- The edit pencil sits at the end of each row.
- Page controls at the bottom move between pages.

The detail page shows the code badge, **Branch**, **Email**, **Category**, **Manager**,
the list of **Members**, and any category-specific fields under **Properties**.

## Buttons and destinations

| Control | Exact label | What it does | Destination |
|---|---|---|---|
| Add group | **Add** | Opens the form for a new group | Opens a separate form page |
| Row name | the group name | Opens the group detail page | Opens the group detail page |
| Edit | pencil icon or **Edit** | Opens the edit form | Opens a separate edit page |
| Save new group | **Save Employee Group** | Creates the group and its memberships | Returns to the detail page with a success message |
| Save changes | **Save Changes** | Saves the group, manager, and members | Returns to the detail page with a success message |
| Cancel | **Cancel** | Leaves without saving | Returns to the previous page |
| Back | **Back to Employee Groups** | Returns to the list | Opens the Employee Groups list |
| Search members | **Search employees...** | Filters the member checklist | Updates the list in place |
| Choose manager | **Manager** select | Picks the group's manager | Updates the form; the manager joins the members |
| Choose branch | **Branch** select | Sets the group's branch | Stays on the form |

## Rules and consequences

- A group name is required, must be unique inside the company, and can be at most 255
  characters.
- Choosing a manager automatically adds that employee to the members. The form says so
  under the select.
- Members are managed with a checklist on the form, not on the detail page.
- The branch and category are optional but decide where the group belongs and which
  extra fields it shows.
- A group cannot be deleted from this page.

## If something goes wrong

**“Name can't be blank.”**
Enter a group name before saving.

**“Name has already been taken.”**
Another group in the company already uses that name.

**The manager is not in the member list.**
Select the manager again; the form adds them automatically. If the employee is not
selectable, check that they belong to this company.

**“Failed to load employee groups.”**
The list did not load. Reload the page. If it keeps failing, open **System** → **Help
Center**.

**“Failed to load employee group.”** or **“Employee Group not found.”**
The group may have been removed, or the page did not load. Go back to
**Organization** → **Employee Groups** and open it again.

**“Employee group not found.”**
The group was removed while you were editing its members. Reload the page.

## Why can't I see it?

The page needs permission to read employee groups. If the item is missing from your
sidebar, your role does not include it. Ask the company owner to check your role on the
Permissions page. **Add** and the edit pencil need separate create and update
permissions.

## Mobile

Employee Groups is not part of the mobile app. Open the product in a desktop browser.

## Related pages

- [Employees](employees.md) — the people you add as members.
- [Departments](departments.md) — the broader organisational unit.
- [Branches](branches.md) — where the group works.

## Not available yet

- Deleting a group.
- Adding or removing members from the group's detail page.
- A group schedule or shift pattern of its own.
