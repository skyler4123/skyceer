---
id: sales-refunds
title: Refunds
kind: sidebar
group: Sales
sidebar_item: Refunds
mobile: web-only
audience: [employee]
permissions: permission-based
depth: quick
related: [sales-invoices, sales-orders, sales-customers, sales-purchases]
last_verified: 2026-12-05
---

# Refunds

## What is this page for?

A refund records money or value given back to a customer: cash returned, a product
exchanged, a service credited. It carries the customer, the amount, the reason, and the
approval history.

## Where do I find it?

Open **Sales** → **Refunds** in the sidebar.

The page is web-only. It is available to anyone whose role includes reading refunds;
creating needs create, and approving or rejecting needs update.

## What do I see?

A filter bar with a **Category** select and a **Search** button.

Below it, a table with **Name**, **Code**, **Type**, and **Status**.

- The refund name links to its detail page.
- The edit pencil sits at the end of each row.
- Page controls at the bottom move between pages.

The refund detail page shows **Type**, **Amount**, **Reason**, **Customer**, **Workflow**,
and an **Audit Log** of the changes, with **Approve** and **Reject** when it is awaiting a
decision.

## Buttons and destinations

| Control | Exact label | What it does | Destination |
|---|---|---|---|
| Add refund | **Add** | Opens the form for a new refund | Opens a separate form page |
| Row name | the refund name | Opens the refund detail page | Opens the refund detail page |
| Edit | pencil icon | Opens the edit form | Opens a separate edit page |
| Save new refund | **Save Refund** | Creates the refund | Returns to the detail page with a success message |
| Save changes | **Save Changes** | Saves the edited fields | Returns to the detail page with a success message |
| Approve | **Approve** | Accepts the refund and advances it | Posts the action and refreshes |
| Reject | **Reject** | Refuses the refund | Posts the action and refreshes |
| Back | **Back to Refunds** | Returns to the list | Opens the Refunds list |

## Rules and consequences

- A refund needs a name, a type, and an amount.
- The type is Cash, Product, Service, or Credit. It describes what is given back, not how
  it is paid.
- The customer is optional; a refund without one cannot be tied to a customer history.
- The reason is the explanation a reviewer reads before approving.
- Approval and rejection move the refund's workflow and are written to the audit log.
- A refund does not change stock on its own. Returning a product to stock needs a stock
  import or an adjustment.

## If something goes wrong

**“Refund not found.”** or **“Failed to load refund.”**
The refund was removed, or the page did not load. Go back to **Sales** → **Refunds** and
open it again.

**The Approve or Reject button is missing.**
The refund is not at a step that needs a decision, or your role lacks update permission.

**The amount is wrong.**
Edit the refund before it is approved. After approval, the change is recorded in the audit
log.

**The product was not returned to stock.**
A refund records the money, not the stock. Use a stock import or adjustment for the
returned units.

## Why can't I see it?

The page needs permission to read refunds. If the item is missing from your sidebar, your
role does not include it. Approving needs update permission. Ask the company owner to
check your role on the Permissions page.

## Mobile

Refunds is not part of the mobile app. POS-paid sales are refunded through this workflow
on desktop.

## Related pages

- [Invoices](invoices.md) — the bill a refund can belong to.
- [Orders](orders.md) — the sale being refunded.
- [Customers](customers.md) — who receives the refund.
- [Purchases](purchases.md) — the same approval pattern on the buying side.

## Not available yet

- Posting the money movement from the refund page.
- Refunding part of an invoice line.
- Deleting a refund.
- Refunds from the mobile app.
