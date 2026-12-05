---
id: platform-workflows
title: Workflows
kind: sidebar
group: Platform
sidebar_item: Workflows
mobile: web-only
audience: [employee]
permissions: permission-based
depth: quick
related: [sales-purchases, sales-tickets, platform-categories]
last_verified: 2026-12-05
---

# Workflows

## What is this page for?

A workflow is the approval path a record follows: a purchase or a ticket moves from step
to step until it is approved, rejected, or sent back for rework. This page defines those
steps and the process they belong to.

Purchases and tickets pick up the workflow from their category.

## Where do I find it?

Open **Platform** → **Workflows** in the sidebar.

The page is web-only. It is available to anyone whose role includes reading workflows;
creating and editing need the matching create and update permissions.

## What do I see?

A filter bar with a **Category** select and a search.

Below it, a table with **Code**, the workflow name, **Category**, **Process**, and
**Actions**.

- The workflow name links to its detail page.
- The edit pencil sits at the end of each row.

The detail page shows **Category**, **Steps**, and **Edit Workflow**.

The edit form has **Name**, **Category**, **Process**, **Description**, and a **Steps**
list. **Add Step** appends a step; each step has a name such as “Manager Approval”.

## Buttons and destinations

| Control | Exact label | What it does | Destination |
|---|---|---|---|
| Add workflow | **Add** | Opens the form for a new workflow | Opens a separate form page |
| Row name | the workflow name | Opens the workflow detail page | Opens the workflow detail page |
| Add step | **Add Step** | Appends a step to the path | Updates the form in place |
| Save new workflow | **Save Workflow** | Creates the workflow | Returns to the detail page with a message |
| Save changes | **Save Changes** | Saves the steps and the fields | Returns to the detail page with a message |
| Edit | **Edit Workflow** | Opens the steps editor | Opens a separate edit page |
| Delete | **Delete Workflow** | Deletes the workflow after confirmation | Returns to the list with “Workflow deleted.” |
| Back | **Back to Workflows** | Returns to the list | Opens the Workflows list |

## Rules and consequences

- A workflow needs a name and a category.
- Steps run in the order they appear. Add a step at the end with **Add Step**.
- **Existing steps cannot be removed.** They carry the audit history of records that
  already passed through them. Adding steps is safe; deleting one is not offered.
- The process type describes what the workflow handles, so it is applied to the right
  records.
- Deleting a whole workflow is possible from the page, but records already using it keep
  their history.
- The category is what links a purchase or ticket to this workflow.

## If something goes wrong

**“Existing steps cannot be removed — they carry the workflow audit history.”**
You tried to remove a step that has already been used. Leave it in place and add a new
step after it instead.

**A purchase has no approval buttons.**
Its category may not resolve to a workflow, or the workflow has no step left to act on.
Check the category and the workflow steps.

**“Workflow not found.”** or **“Failed to load workflow.”**
The workflow was removed, or the page did not load. Go back to the list.

**“Failed to load workflows.”**
The list did not load. Reload the page. If it keeps failing, open **System** → **Help
Center**.

## Why can't I see it?

The page needs permission to read workflows. If the item is missing from your sidebar,
your role does not include it. Ask the company owner to check your role on the
Permissions page.

## Mobile

Workflows is not part of the mobile app. Approvals happen on the purchase or ticket page
in a desktop browser.

## Related pages

- [Purchases](../sales/purchases.md) — a record that uses the workflow.
- [Tickets](../sales/tickets.md) — the same approval pattern.
- [Categories](categories.md) — the bridge between a record and its workflow.

## Not available yet

- Removing a step that has already been used.
- Reordering steps.
- Conditional branches inside a workflow.
- Workflow editing from the mobile app.
