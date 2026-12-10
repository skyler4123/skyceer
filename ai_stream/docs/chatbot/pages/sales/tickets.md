---
id: sales-tickets
title: Tickets
kind: sidebar
group: Sales
sidebar_item: Tickets
mobile: web-only
audience: [employee]
permissions: permission-based
depth: quick
related: [sales-purchases, inventory-suppliers, organization-employees, sales-orders]
last_verified: 2026-12-05
---

# Tickets

## What is this page for?

A ticket is an internal request that needs approval: a purchase request, an expense, a
maintenance job. It carries a supplier or vendor, a needed-by date, item lines, an
approval workflow, and a comment thread.

Tickets use the same approval pattern as purchases, so a team can route requests to the
right approver.

## Where do I find it?

Open **Sales** → **Tickets** in the sidebar.

The page is web-only. It is available to anyone whose role includes reading tickets;
creating needs create, and editing, approving, or rejecting need update.

## What do I see?

A filter bar with a **Category** select and a **Search** button.

Below it, a table with **Name**, **Code**, **Status**, and **Category**.

- The ticket name links to its detail page.
- The edit pencil sits at the end of each row.
- Page controls at the bottom move between pages.

The ticket detail page shows **Category**, **Supplier**, **Needed By**, **Total**,
**Workflow**, **History**, the category fields under **Properties**, and a **Comments**
section.

On the detail page, the approval bar shows an optional **Note (optional)** field with
**Approve**, **Reject**, and **Rework**. The comment box below reads “Write a comment...”
with a **Post** button.

## Buttons and destinations

| Control | Exact label | What it does | Destination |
|---|---|---|---|
| Add ticket | **Add** | Opens the form for a new ticket | Opens a separate form page |
| Row name | the ticket name | Opens the ticket detail page | Opens the ticket detail page |
| Edit | pencil icon or **Edit Ticket** | Opens the form, where items are added | Opens a separate edit page |
| Add item | **Add Item** | Adds an item line with quantity and unit price | Updates the edit form in place |
| Save new ticket | **Save Ticket** | Creates the ticket header | Returns to the detail page with a success message |
| Save changes | **Save Changes** | Saves the header and item lines | Returns to the detail page with a success message |
| Approve | **Approve** | Advances the ticket to the next step | Posts the action and refreshes |
| Reject | **Reject** | Stops the ticket with the note | Posts the action and refreshes |
| Rework | **Rework** | Sends the ticket back for changes | Posts the action and refreshes |
| Post comment | **Post** | Adds the comment to the thread | Posts the comment and refreshes |
| Back | **Back to Tickets** | Returns to the list | Opens the Tickets list |

## Rules and consequences

- A ticket needs a name and a category.
- The create form captures the header only; **items are added on the edit page** with
  **Add Item**.
- Approving, rejecting, and reworking move the workflow and write to the history. The
  optional note becomes part of that record.
- Comments are kept in order and cannot be edited or deleted after posting.
- The supplier, needed-by date, and total are shown on the detail page for the approver.
- Tickets cannot be archived or deleted from this page.

## If something goes wrong

**The ticket has no items.**
Open it, use **Edit Ticket**, then **Add Item** for each line and save.

**“Failed to advance ticket.”**
The approval did not go through. Reload the page; the buttons show the current step.

**“Failed to post comment.”**
The comment was not saved. Type it again and press **Post**.

**The Approve button is missing.**
The ticket is not at a step that needs your decision, or your role lacks update
permission.

**“Failed to load tickets.”** or **“Failed to load ticket.”**
The page did not load. Reload it.

**“Ticket not found.”**
The ticket was removed, or the link is stale. Go back to the list.

## Why can't I see it?

The page needs permission to read tickets. If the item is missing from your sidebar, your
role does not include it. Approving needs update permission on tickets. Ask the company
owner to check your role on the Permissions page.

## Mobile

Tickets is not part of the mobile app. Open the product in a desktop browser.

## Related pages

- [Purchases](purchases.md) — the same approval pattern on the buying side.
- [Suppliers](../inventory/suppliers.md) — the vendor on the ticket.
- [Employees](../organization/employees.md) — the people who raise and approve tickets.
- [Orders](orders.md) — the selling side.

## Not available yet

- Archiving a ticket from this page.
- Assigning a ticket to a specific approver from the detail page.
- Attaching files to a ticket or a comment.
- Tickets from the mobile app.
