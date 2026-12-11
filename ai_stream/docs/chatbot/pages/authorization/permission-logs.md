---
id: authorization-permission-logs
title: Permission Logs
kind: sidebar
group: Authorization
sidebar_item: Permission Logs
mobile: web-only
audience: [employee]
permissions: permission-based
depth: quick
related: [authorization-permissions, authorization-roles, authorization-policies, concept-access-control, task-set-up-and-use-a-role]
last_verified: 2026-12-11
---

# Permission Logs

## What is this page for?

This is the audit trail for access changes. Every time someone switches a policy on or
off, changes tag conditions, or adds a resource to a role, a row is written here with
who did it, when, and what changed.

Use it to answer “who gave this role that access?” and “when did this change?”. It is
read-only: nothing on this page can be edited or deleted.

## Where do I find it?

Open **Authorization** → **Permission Logs** in the sidebar.

The page is web-only. It is available to anyone whose role includes reading permission
logs, so a manager can review history without being the owner.

## What do I see?

A filter bar with **Role**, **Resource**, and **Action** selects, plus **From** and
**To** date fields and a **Search** button. Each select starts at “All Roles”, “All
Resources”, or “All Actions”.

Below it, a table with these columns:

- **When** — the date and time of the change.
- **Role** — the role that was changed. The name is kept as it was at the time.
- **Policy** — the policy involved, or the resource and action for a bulk change.
- **Action** — a coloured badge: Granted, Revoked, Conditions changed, or Resource
  added.
- **Changed By** — the employee who made the change.
- **Actions** — an eye icon that opens the full entry.

The newest entry is at the top. Page controls at the bottom move through the history.

The entry page shows the action badge, who changed it, when, the role, the policy, the
resource, the policy action, the status before and after, and the tag conditions before
and after.

## Buttons and destinations

| Control | Exact label | What it does | Destination |
|---|---|---|---|
| Filter | **Search** | Reloads the list with the chosen role, resource, action, and date range | Reloads the page with the filters in the address bar |
| Open entry | eye icon | Opens the full change record | Opens the entry page |
| Back | **Back** | Returns to the list | Opens Permission Logs |
| Page controls | page numbers and arrows | Moves through older entries | Opens that page of the log |

## Rules and consequences

- The log is append-only. Changes are written when a permission change succeeds; a
  failed change writes nothing.
- Each row records the actor, the role, the policy, the resource, the action, the
  status before and after, and the tag conditions before and after.
- Role and policy names are stored as snapshots. Deleting a role or policy later does
  not erase its entries, and the old names still show.
- The action badges mean:
  - **Granted** — a policy was switched on for a role.
  - **Revoked** — a policy was switched off for a role.
  - **Conditions changed** — the tag conditions of a policy were edited.
  - **Resource added** — a whole resource was added to a role, which writes one row per
    policy created.
- Filters combine: role, resource, action, and date range all apply together.

## If something goes wrong

**“Failed to load permission logs.”**
The list did not load. Reload the page and try again. If it keeps failing, open
**System** → **Help Center** and say that permission logs did not load.

**“Failed to load permission log.”**
The single entry did not load. Go back to the list and open it again.

**The list is empty after filtering.**
The filters are still applied. Choose “All Roles”, “All Resources”, and “All Actions”,
clear the dates, and press **Search**.

**An entry shows a dash instead of a name.**
That change had no role, policy, or employee recorded — for example a bulk resource
change. The rest of the row is still accurate.

**You expected a change but there is no row.**
Only successful changes are logged. If the permission change failed, nothing is
written. Check **Authorization** → **Permissions** for the current state.

## Why can't I see it?

The page needs permission to read permission logs. If the item is missing from your
sidebar, your role does not include it. Ask the company owner to check your role on the
Permissions page.

## Mobile

Permission Logs is not part of the mobile app. Open the product in a desktop browser.

## Related pages

- **Authorization** → **Permissions** — where the changes are made.
- **Authorization** → **Roles** — the roles named in the log.
- **Authorization** → **Policies** — the policies named in the log.
- [How roles and permissions work](../../concepts/access-control.md) — how roles, policies, and permissions fit together.
- [Set up and use a role](../../tasks/set-up-and-use-a-role.md) — the step-by-step recipe.

## Not available yet

- Exporting the log.
- Editing or deleting an entry; the log is append-only.
- Opening the affected role or policy directly from a log row.
