---
id: sales-orders
title: Orders
kind: sidebar
group: Sales
sidebar_item: Orders
mobile: web-only
audience: [employee]
permissions: permission-based
depth: quick
related: [sales-customers, sales-invoices, sales-refunds, sales-tickets]
last_verified: 2026-12-05
---

# Orders

## What is this page for?

An order is a customer's request to buy: who ordered, which employee is credited, how
it is fulfilled, and where it is in the workflow. Orders are created here or by the POS,
and invoices, receipts, and refunds hang off them.

## Where do I find it?

Open **Sales** → **Orders** in the sidebar.

The page is web-only. It is available to anyone whose role includes reading orders;
creating and editing need the matching create and update permissions.

## What do I see?

A filter bar with a **Category** select, a **Branch** select, and a **Search** button.

Below it, a table. The columns come from the Dynamic Tables configuration for this page;
by default they are **Order Name**, **Order Code**, and **Status**, and **Category** is
inserted after the name.

- The order name links to its detail page.
- The edit pencil sits at the end of each row.
- Page controls at the bottom move between pages.

The order detail page shows **Type**, **Status**, **Fulfilment channel** (In Store,
Online, or Walk-in), **Fulfilment status** (such as Unfulfilled), **Currency**,
**Category**, **Employee** (or “Unattributed”), the category fields under **Properties**,
and **Edit Order**.

## Buttons and destinations

| Control | Exact label | What it does | Destination |
|---|---|---|---|
| Add order | **Add** | Opens the form for a new order | Opens a separate form page |
| Row name | the order name | Opens the order detail page | Opens the order detail page |
| Edit | pencil icon or **Edit Order** | Opens the edit form | Opens a separate edit page |
| Save new order | **Save Order** | Creates the order | Returns to the detail page with a success message |
| Save changes | **Save Changes** | Saves the edited fields | Returns to the detail page with a success message |
| Cancel | **Cancel** | Leaves without saving | Returns to the previous page |
| Back | **Back to Orders** | Returns to the list | Opens the Orders list |

## Rules and consequences

- An order name is required.
- The customer and employee are optional. An order with no employee is shown as
  “Unattributed” and its revenue is left out of employee KPIs.
- The fulfilment channel and fulfilment status describe how the order is delivered; they
  are separate from the order's own status.
- An order created here is a header. Lines, payments, and receipts are produced by the
  POS and the sales flows, not by this form.
- Orders cannot be deleted from this page.

## If something goes wrong

**“Order not found.”** or **“Failed to load order.”**
The order was removed, or the page did not load. Go back to **Sales** → **Orders** and
open it again.

**“Failed to load orders.”**
The list did not load. Reload the page. If it keeps failing, open **System** → **Help
Center**.

**The order has no customer or employee.**
Both fields are optional. Fill them on the edit page so the order appears under the right
customer and in employee reports.

**The total looks wrong.**
Totals come from the order's lines and payments, which are created by the sales flow.
Check the related invoice or receipt.

## Why can't I see it?

The page needs permission to read orders. If the item is missing from your sidebar, your
role does not include it. Ask the company owner to check your role on the Permissions
page.

## Mobile

Orders is not part of the mobile app. POS and the mobile consoles create orders.

## Related pages

- [Customers](customers.md) — who the order belongs to.
- [Invoices](invoices.md) — the bill for an order.
- [Refunds](refunds.md) — money returned against a paid order.
- [Tickets](tickets.md) — approval documents that can follow an order.

## Not available yet

- Adding order lines from this page.
- Deleting an order.
- Changing the fulfilment status from the order page.
- Creating orders from the mobile app.
