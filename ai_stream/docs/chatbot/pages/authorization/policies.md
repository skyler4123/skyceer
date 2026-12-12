---
id: authorization-policies
title: Policies
kind: sidebar
group: Authorization
sidebar_item: Policies
mobile: web-only
audience: [employee]
permissions: permission-based
depth: quick
related: [authorization-permissions, authorization-roles, authorization-permission-logs, concept-access-control, task-set-up-and-use-a-role]
last_verified: 2026-12-11
---

# Policies

## What is this page for?

A policy is one access rule: a resource, the action allowed on it, and optionally the
branch it applies to. This page is a read-only reference list of the policies your
company has. It does not change anything — policies are switched on or off for a role
on the Permissions page.

## Where do I find it?

Open **Authorization** → **Policies** in the sidebar.

The page is web-only. It is available to anyone whose role includes reading policies,
so a manager or supervisor may see it without being the owner.

## What do I see?

A table with these columns:

- **Policy Name** — the policy name, with its code underneath. When a policy has no
  code, the line says “No code”.
- **Resource** — what the policy covers, such as orders, employees, or invoices.
- **Action** — the action the policy allows, such as read, create, update, or delete.
- **Branch** — the branch the policy is limited to, or “All branches” when it applies
  everywhere.
- **Status** — a badge showing whether the policy is active.

Under the table it shows “Showing N policies”. Rows are not clickable, because there
is no detail page to open.

## Buttons and destinations

| Control | Exact label | What it does | Destination |
|---|---|---|---|
| Page help | info icon | Opens the help panel for this page | Opens a panel; no page change |
| Previous | **Previous** | Previous page of the list | Not active on this page |
| Next | **Next** | Next page of the list | Not active on this page |

There are no buttons that create, edit, or delete a policy on this screen.

## Rules and consequences

- This screen is read-only. Nothing you click here changes access.
- Each row is one policy belonging to the company.
- A policy with a branch applies only in that branch. “All branches” means the policy
  is not limited to a location.
- The status badge describes the policy record itself, not whether a particular role
  has it switched on. Role access is shown on the Permissions page.
- The list shows the first 20 policies. The rest are not reachable from this screen
  yet.

## If something goes wrong

**The table stays empty or the page stays blank.**
The list did not load. Reload the page. If it still fails, open **System** → **Help
Center** and say that the Policies list did not load.

**A policy you expected is not in the list.**
The screen shows the first 20 policies and has no search or filter. Open **System** →
**Help Center** if you need a policy that is not visible.

**You cannot find where to grant a policy.**
Granting happens per role, not here: open **Authorization** → **Permissions**.

## Why can't I see it?

The page needs permission to read policies. If the item is missing from your sidebar,
your role does not include it. Ask the company owner to check your role on the
Permissions page.

## Mobile

Policies is not part of the mobile app. Open the product in a desktop browser.

## Related pages

- **Authorization** → **Permissions** — switch a policy on or off for a role.
- **Authorization** → **Roles** — create and rename roles.
- **Authorization** → **Permission Logs** — the history of permission changes.
- [How roles and permissions work](../../concepts/access-control.md) — how roles, policies, and permissions fit together.
- [Set up and use a role](../../tasks/set-up-and-use-a-role.md) — the step-by-step recipe.

## Not available yet

- Creating, editing, or deleting a policy from this screen.
- Searching or filtering the list.
- Paging past the first 20 policies: the **Previous** and **Next** controls under the
  table are not active.
