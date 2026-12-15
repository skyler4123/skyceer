---
id: sales-customers
title: Customers
kind: sidebar
group: Sales
sidebar_item: Customers
mobile: web-only
audience: [employee]
permissions: permission-based
depth: quick
related: [sales-orders, sales-invoices, sales-customer-profiles, sales-refunds, concept-dynamic-specialization, task-create-a-specialized-kind]
last_verified: 2026-12-11
---

# Customers

## What is this page for?

A customer is the person or business that buys: a walk-in, a company account, a member.
The customer record carries the name, contact email, type, and category that orders and
invoices point at.

## Where do I find it?

Open **Sales** → **Customers** in the sidebar.

The page is web-only. It is available to anyone whose role includes reading customers;
creating and editing need the matching create and update permissions.

## What do I see?

A filter bar with a **Category** select, a **Branch** select, and a **Search** button.

Below it, a table. The columns come from the Dynamic Tables configuration for this page;
by default they are **Customer Name**, **Code**, and **Status**, and **Category** is
inserted after the name.

- The customer name links to its detail page.
- The edit pencil sits at the end of each row.
- Page controls at the bottom move between pages.

The customer detail page shows the code badge, **Email**, **Type**, **Status**,
**Category**, the category fields under **Properties**, and **Edit Customer**.
Category fields labelled sensitive start hidden in tables and show masked in lists and
details unless you are the company owner or the customer the record belongs to. Fields
with no sensitive label are treated as not personal data and behave normally.

## Buttons and destinations

| Control | Exact label | What it does | Destination |
|---|---|---|---|
| Add customer | **Add** | Opens the form for a new customer | Opens a separate form page |
| Row name | the customer name | Opens the customer detail page | Opens the customer detail page |
| Edit | pencil icon or **Edit Customer** | Opens the edit form | Opens a separate edit page |
| Save new customer | **Save Customer** | Creates the customer | Returns to the detail page with a success message |
| Save changes | **Save Changes** | Saves the edited fields | Returns to the detail page with a success message |
| Cancel | **Cancel** | Leaves without saving | Returns to the previous page |
| Back | **Back to Customers** | Returns to the list | Opens the Customers list |

## Rules and consequences

- The Export button tooltip warns that sensitive values are masked for most people and hidden columns are skipped in the file.

- The customer form shows a reminder under Properties when the category has fields: sensitive fields stay hidden and masked, and when none are labelled sensitive the reminder says fields are treated as not personal data by default.

- The list page shows a "Sensitive fields are protected" notice when the selected category has sensitive fields; when none are labelled sensitive it shows a reminder that fields are treated as not personal data by default.


- A customer name is required.
- The customer type describes the relationship, for example a small business or an
  individual.
- The category decides which extra fields appear under **Properties**.
- Search and filters skip values in fields labelled sensitive on customer records;
  fields labelled not personal data or basic — including unlabelled fields — search
  and filter normally. Use the name, code, and configured standard columns to find a
  record when its value sits in a sensitive field.
- To work with sensitive fields safely: label them in **Platform** → **Dynamic
  Properties** before entering data, give edit access only to people who should see real
  values in forms, and do not rely on searching or exporting sensitive values — exports
  skip hidden columns and mask sensitive values for everyone except the company owner,
  platform staff, and the customer the record belongs to.
- A specialized kind of customer — a student, a patient, a wholesale
  buyer — is a category on customers, not a separate screen. Create it in
  **Platform** → **Categories**, then define its fields in
  **Platform** → **Dynamic Properties**.
- Orders, invoices, and profiles point at the customer record, so renaming a customer
  updates every page that shows the name.
- Customers cannot be deleted from this page.

## If something goes wrong

**The form will not submit and the name field is highlighted.**
A customer name is required.

**“Customer not found.”** or **“Failed to load customer.”**
The customer was removed, or the page did not load. Go back to **Sales** → **Customers**
and open it again.

**“Failed to load customers.”**
The list did not load. Reload the page. If it keeps failing, open **System** → **Help
Center**.

**An order has no customer.**
The customer on an order is optional. Open the order and choose the customer, or create
the customer first.

## Why can't I see it?

The page needs permission to read customers. If the item is missing from your sidebar,
your role does not include it. Ask the company owner to check your role on the
Permissions page.

## Mobile

Customers is not part of the mobile app. The POS can create a customer during checkout.

## Related pages

- [Orders](orders.md) — what the customer bought.
- [Invoices](invoices.md) — the bills sent to the customer.
- [Customer Profiles](customer-profiles.md) — extra detail attached to the customer.
- [Specialized kinds of records](../../concepts/dynamic-specialization.md) — how kinds like students are built from customers.
- [Create a specialized kind of record](../../tasks/create-a-specialized-kind.md) — the step-by-step recipe.
- [Refunds](refunds.md) — money returned to the customer.

## Not available yet

- Deleting a customer.
- A customer ledger or balance on the detail page.
- Creating customers from the mobile app.
