---
id: concept-access-control
title: How roles and permissions work
kind: concept
related: [task-set-up-and-use-a-role, authorization-roles, authorization-permissions, authorization-policies, authorization-permission-logs, organization-employees]
last_verified: 2026-12-11
---

# How roles and permissions work

## What is this concept for?

How to use a role: what a role, a policy, and a permission are, how they fit
together, and how an employee gets access through them. Use this when the
question is about setting up a role, giving someone access, or why a screen
is missing from the sidebar.

Access in Skyceer is decided per role, never per employee. A **role** is a
named access profile, such as a cashier or a manager. A **policy** is one
capability: an action (read, create, update, delete, and other actions) on
one kind of record, sometimes limited to one branch. A **permission** is the
link that switches a policy on for a role — employees in that role can then
do that thing.

## The pattern

Three parts, each owned by one screen:

1. **Role** — the profile itself. The company owner creates roles in
   **Authorization** → **Roles** and gives each a name, a business type
   (Administrative, Management, Technical, or Support), and a description.
   Creating a role also creates its notification tag ("All Cashier" for a
   Cashier role) that people subscribe to for broadcasts.
2. **Policy** — one capability. Policies are listed for reference in
   **Authorization** → **Policies** (read-only; the list shows the first 20).
   A policy's status badge describes the policy record itself, not whether
   a role has it switched on.
3. **Permission** — the switch. In **Authorization** → **Permissions** the
   owner adds a resource to a role and switches its policies on or off.
   Everyone in the role gets exactly the switched-on actions.

An employee receives a role when the employee record is created: only the
company owner sees the **Role** select on the new-employee form, in
**Organization** → **Employees**. Afterwards the role is shown read-only on
the detail page.

## What each part owns

- **Roles** owns the profile and its notification tag — not what the role
  may do. Renaming a role renames its tag; deleting a role deletes the tag
  and every subscription to it.
- **Permissions** owns the switching. It is owner-only: no role grant opens
  it. Adding a resource creates that resource's full set of policies for
  the role, all switched off; the owner then switches on what the role
  needs. A policy dialog also holds tag conditions — key/value filters
  combined with AND (all must match); leave them empty for no tag
  filtering. Switching a policy off removes that action for everyone in
  the role, not just one employee.
- **Policies** owns nothing editable. It is the reference list only;
  granting happens on the Permissions page.
- **Permission Logs** owns the history. Every successful switch, condition
  change, or resource addition is recorded with who changed it and when.
  The log is read-only and append-only.
- **Employees** owns the assignment moment. The role is chosen at creation
  and shown read-only afterwards.

## Rules and limits

- Permissions are changed per role, not per employee. To change what one
  person can do, change their role's switched-on policies — that changes
  it for everyone in the role.
- Only the company owner can create roles, change permissions, and choose
  a role for a new employee. The Roles and Permissions screens are
  owner-only; no role grant opens them.
- The built-in owner role is fixed: it cannot be created, edited, or
  deleted, and it is not shown on the Permissions page. The company owner
  has full access.
- A role name must be unique in the company and at most 100 characters.
  The business type is required.
- A role can hold a resource only once. Adding it again is refused; expand
  its section and use the policy toggles instead.
- Changing an employee's role after the employee was created is not
  available yet. The role is chosen at creation and then shown read-only.
- Removing a resource from a role is not available yet. Switch its
  policies off instead.
- Setting permissions for one employee without changing the whole role is
  not available yet.
- There is no way to open an owner-only screen without being the owner,
  and permission changes cannot be hidden from Permission Logs.

## Why can't I see a screen?

Screens appear in the sidebar only when the employee's role includes the
matching permission. If an item is missing, the role does not include it —
ask the company owner to check the role on **Authorization** →
**Permissions**. Roles and Permissions themselves are owner-only, so a
missing Authorization item usually means "ask the owner," not "grant
yourself access."

## Related pages

- [Set up and use a role](../tasks/set-up-and-use-a-role.md) — the step-by-step recipe.
- [Roles](../pages/authorization/roles.md) — create and rename roles.
- [Permissions](../pages/authorization/permissions.md) — switch policies on or off for a role.
- [Policies](../pages/authorization/policies.md) — the read-only list of policies.
- [Permission Logs](../pages/authorization/permission-logs.md) — who changed what, and when.
- [Employees](../pages/organization/employees.md) — where a new employee's role is chosen.
