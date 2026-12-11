---
id: authorization-roles
title: Roles
kind: sidebar
group: Authorization
sidebar_item: Roles
mobile: web-only
audience: [owner]
permissions: owner-only
depth: quick
related: [authorization-permissions, authorization-permission-logs, organization-employees, concept-access-control, task-set-up-and-use-a-role]
last_verified: 2026-12-11
---

# Roles

## What is this page for?

A role is a named access profile, such as a cashier or a manager. You create roles
here, give each one a business type and a description, and then switch its policies
on or off on the Permissions page.

Every role also owns a notification tag named “All” plus the role name (for example
“All Cashier”). That tag is what people subscribe to when they want broadcasts for
that role, so renaming or deleting a role affects those subscriptions.

## Where do I find it?

Open **Authorization** → **Roles** in the sidebar.

The page is web-only and owner-only. If you are not the company owner, the item is
not available to you.

## What do I see?

A table with these columns:

- **Name** — the role name. The name is a link to the role's detail page.
- **Description** — free text, or a dash when empty.
- **Business Type** — one of Administrative, Management, Technical, or Support. The
  built-in owner role shows Owner.
- **Notification Tag** — the paired tag name that people subscribe to.
- **Actions** — a pencil icon that opens the edit form.

The built-in owner role appears in the list, but its Actions cell shows a dash because
it cannot be edited or deleted.

Page controls at the bottom move between pages of the list.

The role detail page shows the role name, description, business type badge, and
notification tag badge. For every role except owner it also shows **Edit Role** and
**Delete Role**.

## Buttons and destinations

| Control | Exact label | What it does | Destination |
|---|---|---|---|
| Page help | info icon | Opens the help panel for this page | Opens a panel; no page change |
| Add role | **Add** | Opens the form for a new role | Opens a separate form page |
| Row name | the role name | Opens the role detail page | Opens the role detail page |
| Edit | pencil icon | Opens the form with the role's current values | Opens a separate edit page |
| Save new role | **Save Role** | Creates the role and its notification tag | Returns to the role detail page with a success message |
| Save changes | **Save Changes** | Saves the name, business type, and description | Returns to the role detail page with a success message |
| Cancel edit | **Cancel** | Leaves without saving | Returns to the role detail page |
| Back | **Back to Roles** | Returns to the list | Opens the Roles list |
| Delete role | **Delete Role** | Asks for confirmation, then deletes the role and its notification tag | Returns to the Roles list |
| Page controls | page numbers and arrows | Moves between pages of roles | Opens that page of the list |

The delete confirmation names the role and warns that its notification tag is removed
as well, so subscribers stop receiving that role's broadcasts.

## Rules and consequences

- Role names must be unique inside the company. A duplicate shows
  “A role with this name already exists.”
- A name is required and can be at most 100 characters.
- The business type is required. New roles can be Administrative, Management,
  Technical, or Support; only the built-in owner role uses the owner type.
- Creating a role also creates its notification tag.
- Renaming a role renames its tag. The success message tells you the new tag name.
- Deleting a role deletes its tag and every subscription to it. The confirmation warns
  you first, and the success message reports how many subscriptions were removed.
- The owner role is protected. It cannot be created, changed, or deleted from this
  page.
- Changes take effect after the page reloads; there is no Save button on the list.

## If something goes wrong

**“A role with this name already exists.”**
Another role in the company already uses that name. Choose a different name.

**“Name can't be blank.”**
Enter a name before saving.

**“The owner role is managed by the system and cannot be changed here.”**
You tried to edit the owner role. It is fixed; change the other roles instead.

**“The owner role cannot be deleted.”**
The owner role cannot be removed. Deactivate or delete a different role.

**“Role not found.”** or **“Failed to load role.”**
The role may have been deleted in another tab, or the page did not load. Go back to
**Authorization** → **Roles** and open the role again. If it still fails, open
**System** → **Help Center**.

**“Failed to load roles”**
The list did not load. Reload the page. If it still fails, open **System** → **Help
Center**.

## Why can't I see it?

Roles is owner-only. If you are signed in as anything other than the company owner,
the item is not in your sidebar and the page is not available. Ask the owner to make
the change.

## Mobile

Roles is not part of the mobile app. Open the product in a desktop browser.

## Related pages

- **Authorization** → **Policies** — the read-only list of policies.
- **Authorization** → **Permissions** — switch policies on or off for a role.
- **Authorization** → **Permission Logs** — who changed what, and when.
- **Organization** → **Employees** — where employees show their role.
- [How roles and permissions work](../../concepts/access-control.md) — how roles, policies, and permissions fit together.
- [Set up and use a role](../../tasks/set-up-and-use-a-role.md) — the step-by-step recipe.

## Not available yet

- Assigning a role to an employee from this screen. The Employees page shows roles
  read-only.
- Adding a new business type.
- Copying an existing role.
