---
id: sales-invoices
title: Invoices
kind: sidebar
group: Sales
sidebar_item: Invoices
mobile: web-only
audience: [employee]
permissions: permission-based
depth: quick
related: [sales-orders, sales-customers, tax-data, sales-refunds]
last_verified: 2026-12-05
---

# Invoices

## What is this page for?

An invoice is the bill for a sale or a subscription. It records the customer, the
amount, the due date, and the tax code used, and it is the record Tax Data reads for
output tax.

## Where do I find it?

Open **Sales** → **Invoices** in the sidebar.

The page is web-only. It is available to anyone whose role includes reading invoices;
creating and editing need the matching create and update permissions.

## What do I see?

A filter bar with a **Category** select, a **Branch** select, and a **Search** button.

Below it, a table. The columns come from the Dynamic Tables configuration for this page;
by default they are **Invoice Name**, **Invoice Code**, and **Status**, and **Category**
is inserted after the name.

- The invoice name links to its detail page.
- The edit pencil sits at the end of each row.
- Page controls at the bottom move between pages.

The invoice detail page shows **Type** (Subscription or Sales), **Status**, **Amount**,
**Due Date**, **Category**, the category fields under **Properties**, and **Edit
Invoice**.

## Buttons and destinations

| Control | Exact label | What it does | Destination |
|---|---|---|---|
| Add invoice | **Add** | Opens the form for a new invoice | Opens a separate form page |
| Row name | the invoice name | Opens the invoice detail page | Opens the invoice detail page |
| Edit | pencil icon or **Edit Invoice** | Opens the edit form | Opens a separate edit page |
| Save new invoice | **Save Invoice** | Creates the invoice | Returns to the detail page with a success message |
| Save changes | **Save Changes** | Saves the edited fields | Returns to the detail page with a success message |
| Cancel | **Cancel** | Leaves without saving | Returns to the previous page |
| Back | **Back to Invoices** | Returns to the list | Opens the Invoices list |

## Rules and consequences

- An invoice name is required.
- The type decides whether the invoice is a one-off **Sales** invoice or a
  **Subscription** invoice.
- The amount and currency are fixed once saved; editing them changes what the invoice
  reports.
- The due date is used for ageing and for Tax Data periods that filter by due date.
- The invoice's tax code feeds **Tax** → **Tax Data**. Changing it after the sale changes
  the tax reported for this invoice.
- Invoices cannot be deleted from this page.

## If something goes wrong

**“Invoice not found.”** or **“Failed to load invoice.”**
The invoice was removed, or the page did not load. Go back to **Sales** → **Invoices** and
open it again.

**“Failed to load invoices.”**
The list did not load. Reload the page. If it keeps failing, open **System** → **Help
Center**.

**The amount or due date is wrong.**
Open the invoice and use **Edit Invoice**. Changes are recorded against the invoice, so
check with the owner before changing a paid one.

**The invoice is missing from Tax Data.**
Tax Data only reads the sources switched on in Tax Config, and it skips the statuses
excluded there. Check **Tax** → **Tax Config**.

## Why can't I see it?

The page needs permission to read invoices. If the item is missing from your sidebar,
your role does not include it. Ask the company owner to check your role on the
Permissions page.

## Mobile

Invoices is not part of the mobile app. POS prints and issues receipts, not invoices.

## Related pages

- [Orders](orders.md) — what the invoice bills.
- [Customers](customers.md) — who the invoice belongs to.
- [Refunds](refunds.md) — money returned against a paid invoice.
- **Tax** → **Tax Data** — where invoice tax is reviewed.

## Not available yet

- Recording a payment from the invoice page.
- Deleting an invoice.
- Sending the invoice by email.
- Creating invoices from the mobile app.
