---
id: authorization-permissions
title: Permissions
kind: sidebar
group: Authorization
sidebar_item: Permissions
mobile: web-only
audience: [owner]
permissions: owner-only
depth: quick
related: [authorization-roles, authorization-policies, authorization-permission-logs, concept-access-control, task-set-up-and-use-a-role]
last_verified: 2026-12-11
---

# Permissions

## What is this page for?

This is where a role's access is decided. Each role gets a card; each assigned
resource shows its policies as toggle buttons; switching one on grants that action to
every employee in the role.

You also use this page to add a resource to a role. Adding a resource creates its full
set of policies for that role at once, then you switch on the ones the role needs.

## Where do I find it?

Open **Authorization** → **Permissions** in the sidebar.

The page is web-only and owner-only. No role grant can open it; only the company owner
can.

## What do I see?

One card per role, excluding the built-in owner role. Each card shows:

- the role name and description,
- a count such as “4 / 10 active” for the whole role,
- one collapsible section per assigned resource, with its own active count,
- a grid of policy buttons inside each resource. Each button shows the action name and
  a toggle icon: filled when active, outlined when inactive,
- an **Add Resource** button at the bottom of the card.

If the company has no editable roles yet, the page shows the empty state “No Roles
Found” with the hint “Create roles first to manage permissions”.

## Buttons and destinations

| Control | Exact label | What it does | Destination |
|---|---|---|---|
| Page help | info icon | Opens the help panel for this page | Opens a panel; no page change |
| Add a resource | **Add Resource** | Opens a dialog to choose a resource for this role | Opens a dialog; no page change |
| Resource section | resource name | Expands or collapses that resource's policies | Updates the section in place |
| Policy toggle | the action name, with a toggle icon | Opens the dialog to change this one policy | Opens a dialog; no page change |
| Choose resource | **Select Resource** | Lists the resources that are not yet on this role | Stays in the dialog |
| Confirm add | **Add Resource** | Adds the resource and its policies to the role | Closes the dialog, reloads the page, and shows a success message |
| Change status | **Status** toggle | Switches the policy between Active and Inactive | Stays in the dialog until saved |
| Add a condition | **Add Condition** | Adds a key and value row for tag filtering | Updates the dialog in place |
| Save policy | **Save** | Saves the status and tag conditions | Closes the dialog, reloads the page, and shows a success message |
| Cancel policy | **Cancel** | Leaves the policy unchanged | Closes the dialog |
| Close | **Close** | Dismisses the “nothing left to add” dialog | Closes the dialog |

Saving reloads the page. That reload is expected: the counts and toggle colours are
recalculated from the saved state.

## Rules and consequences

- The owner role is not shown here. Its access is fixed.
- Adding a resource assigns every policy for that resource to the role in one step,
  all switched off. Switch on the actions the role needs.
- A role can hold a resource only once. Trying to add it again is refused.
- Switching a policy off removes that action for everyone in the role, not just one
  employee.
- Tag conditions add key-and-value filters to a policy. Several conditions are
  combined with AND, so all of them must match. No conditions means no tag
  filtering.
- Every change is recorded in **Permission Logs** with your name and the time.
- Saving reloads the page so the counts and toggle colours match the saved state.

## If something goes wrong

**“Resource already assigned to this role.”**
That resource is already on the role. Expand its section and use the policy toggles
instead of adding it again.

**“All available resources have already been assigned to this role.”**
There is nothing left to add. Close the dialog and adjust the existing toggles.

**“Invalid resource name.”**
The chosen resource is not available to this company. Reopen the dialog and pick one
from the list.

**“Role not found.”**
The role was deleted in another tab. Reload the page and try again.

**“Failed to add resource.”** or **“Failed to update permission.”**
The change was not saved. Reload the page, check the counts, and try again. If it
keeps failing, open **System** → **Help Center**.

**“Create roles first to manage permissions.”**
The company has no editable roles. Create one in **Authorization** → **Roles** first.

**“No Roles Found.”**
Same cause as above: there is no role to configure yet.

## Why can't I see it?

Permissions is owner-only. If you are not the company owner, the item is not in your
sidebar and the page is not available, even if you can read policies. Ask the owner to
make the change.

## Mobile

Permissions is not part of the mobile app. Open the product in a desktop browser.

## Related pages

- **Authorization** → **Roles** — create and rename the roles listed here.
- **Authorization** → **Policies** — the read-only list of policies.
- **Authorization** → **Permission Logs** — the history of what changed here.
- [How roles and permissions work](../../concepts/access-control.md) — how roles, policies, and permissions fit together.
- [Set up and use a role](../../tasks/set-up-and-use-a-role.md) — the step-by-step recipe.

## Not available yet

- Removing a resource from a role. Switch its policies off instead.
- Setting permissions for one employee without changing the whole role.
- Copying one role's permissions onto another role.
