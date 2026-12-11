---
id: task-set-up-and-use-a-role
title: Set up and use a role
kind: task
related: [concept-access-control, authorization-roles, authorization-permissions, authorization-policies, authorization-permission-logs, organization-employees]
last_verified: 2026-12-11
---

# Set up and use a role

## What is this task for?

Steps to use a role: create the role, switch on the policies it needs,
then choose it when you create the employee. Use this for questions like
"how do I use a role?", "how do I set up a role?", or "how do I give a new
employee access?" For the thinking behind roles, policies, and
permissions, see [How roles and permissions work](../concepts/access-control.md).

## Before you start

- Roles, Permissions, and the **Role** select on the new-employee form are
  owner-only. If you are not the company owner, ask the owner to do these
  steps — there is no way to grant yourself access.
- Decide the role's name, business type, and description first. The name
  must be unique in the company (at most 100 characters); the business
  type is required (Administrative, Management, Technical, or Support).
- Creating a role also creates its notification tag ("All Cashier" for a
  Cashier role), and renaming or deleting the role changes or removes
  that tag and its subscriptions.

## Steps

1. **Create the role.** Open **Authorization** → **Roles** and click
   **Add**. Enter the **Name** (for example Cashier), choose the
   **Business Type**, and add a **Description**. Click **Save Role**. The
   new role starts with no switched-on policies — creating it does not by
   itself give anyone access to anything.
2. **Check what policies exist (optional).** Open **Authorization** →
   **Policies** to see the read-only list of policy names, resources,
   actions, branches, and statuses. Nothing can be changed here; the
   list shows the first 20 policies.
3. **Give the role access.** Open **Authorization** → **Permissions**.
   On the role's card, click **Add Resource** and choose a resource (for
   example orders). Adding a resource creates its full set of policies
   for the role, all switched off. Expand the resource section, click a
   policy button, set the **Status** toggle to **Active** for the actions
   the role needs, add tag conditions only if the actions should be
   narrowed (key/value rows, combined with AND; leave empty for no tag
   filtering), and click **Save**. Saving reloads the page — that is
   expected. Repeat for each resource the role needs. Switching a policy
   off removes that action for everyone in the role.
4. **Give the role to an employee.** Open **Organization** →
   **Employees**, click **Add**, fill in the employee, and choose the
   role in the **Role** select (company owner only). The select starts at
   "No role"; leaving it there means the employee gets no role-based
   access. Click **Save Employee**. The role is chosen at creation — it
   is shown read-only on the detail page afterwards, and changing it
   later is not available yet.
5. **Verify.** Open the saved employee's detail page and confirm the role
   is listed. Open **Authorization** → **Permission Logs** to confirm
   each grant was recorded (the **Granted** badge, with your name and the
   time). The employee sees the newly allowed screens in the sidebar the
   next time they sign in and the page reloads.

## Example: a Cashier role

- Role: **Cashier**, business type **Technical**, notification tag
  "All Cashier".
- Permissions: add the orders resource and switch on reading and
  creating orders; add the products resource and switch on reading.
  Leave everything else off.
- Employee: create the person in **Organization** → **Employees** and
  choose **Cashier** in the **Role** select.
- Result: the Cashier sees only the screens the switched-on policies
  allow, and Permission Logs shows who granted each one.

## Rules and limits

- Permissions are changed per role, not per employee. Changing a switched
  policy changes access for everyone in the role.
- The owner role is fixed and protected: it is not shown on the
  Permissions page, cannot be edited or deleted, and the company owner
  has full access.
- A role can hold a resource only once; removing a resource from a role
  is not available yet — switch its policies off instead.
- Changing an employee's role after creation is not available yet, and
  setting permissions for one employee without changing the whole role
  is not available yet.
- Every successful change on the Permissions page is written to
  Permission Logs; a failed change writes nothing.

## If something goes wrong

**“A role with this name already exists.”**
Another role in the company already uses that name. Choose a different
name.

**“Create roles first to manage permissions.”**
The company has no editable role yet. Create one in **Authorization** →
**Roles** first (step 1).

**“Resource already assigned to this role.”**
That resource is already on the role. Expand its section and use the
policy toggles instead of adding it again.

**The Authorization items are missing from my sidebar.**
Roles and Permissions are owner-only. Ask the company owner to do the
setup, or to check your role on the Permissions page.

**A screen is missing for the employee after setup.**
The role does not include a switched-on policy for that screen, or the
employee was created with "No role". Check the role's toggles in
**Authorization** → **Permissions** and the role shown on the employee's
detail page. Remember: permissions apply per role, so fixing the role
fixes it for everyone in it.

**“Failed to update permission.”**
The change was not saved and nothing was logged. Reload the Permissions
page, check the counts, and try again. If it keeps failing, open
**System** → **Help Center**.

## Related pages

- [How roles and permissions work](../concepts/access-control.md) — roles, policies, and permissions explained.
- [Roles](../pages/authorization/roles.md) — create, rename, and delete roles.
- [Permissions](../pages/authorization/permissions.md) — switch policies on or off for a role.
- [Policies](../pages/authorization/policies.md) — the read-only policy list.
- [Permission Logs](../pages/authorization/permission-logs.md) — the history of permission changes.
- [Employees](../pages/organization/employees.md) — where a new employee's role is chosen.
