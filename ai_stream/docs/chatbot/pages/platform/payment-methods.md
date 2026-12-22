---
id: platform-payment-methods
title: Payment Methods
kind: sidebar
group: Platform
sidebar_item: Payment Methods
mobile: web-only
audience: [employee]
permissions: permission-based
depth: quick
related: [organization-branches, sales-orders, platform-categories]
last_verified: 2026-12-22
---

# Payment Methods

## What is this page for?

Payment methods are the ways the company can take money: cash, bank transfer, card
terminal, and so on. This page shows the company-level list, whether each method is
enabled, and where you configure the banking details each method needs.

Branches then choose which of these methods they accept.

## Where do I find it?

Open **Platform** → **Payment Methods** in the sidebar.

The page is web-only. It is available to anyone whose role includes reading payment
methods; configuring one needs the edit permission.

## What do I see?

A table with **Name**, **Code**, **Mode**, **Banking**, **Status**, and **Actions**.

- **Status** is **Enabled** or **Disabled** for the company.
- **Banking** is **Configured** or **Not Set**, depending on whether the method's account
  details are filled in.
- The edit action opens the configuration page for that method.

The configuration page has **Banking** details with **Mode**, **Business Type**, **Bank
Account Number**, and **Code**, plus an explanation that the banking details are what the
company uses to receive payments through that method.

## Buttons and destinations

| Control | Exact label | What it does | Destination |
|---|---|---|---|
| Configure | edit action | Opens the method's banking settings | Opens the edit page |
| Save | **Save Changes** | Saves the banking details | Returns with a success message |
| Cancel | **Cancel** | Leaves without saving | Returns to the list |

## Rules and consequences

- The list is company-level. A branch can only accept methods that are enabled for the
  company; the branch switch is on **Organization** → **Branches**.
- **Status** controls whether a method is available at all. **Banking** tells you whether
  it is ready to receive money.
- Banking details are optional for cash, but required before a money method can actually
  be used.
- **External QR** needs no banking details in Skyceer: the store's printed QR code lives
  outside the system. It starts disabled for the company; enable it here (just the status,
  nothing to fill in), and a switch appears for each branch. The cashier confirms each
  External QR payment by hand at POS.
- Changing banking details affects new payments only; past payments keep their record.
- A method that is disabled for the company cannot be turned on for a branch: the branch
  switch says “Enable at company level first”.

## If something goes wrong

**A method is missing at a branch.**
The method is disabled for the company, or the branch's own switch is off. Enable it here
first, then on the branch.

**“Not Set” next to a method.**
The banking details are empty. Open the method and fill them in.

**“Payment method updated successfully” is not shown.**
The save did not complete. Reload and try again.

**A payment cannot be taken with a method.**
Check both levels: the company status here, and the branch switch on the branch detail
page.

**“Failed to load payment methods.”**
The list did not load. Reload the page. If it keeps failing, open **System** → **Help
Center**.

## Why can't I see it?

The page needs permission to read payment methods. If the item is missing from your
sidebar, your role does not include it. Editing needs the update permission. Ask the
company owner to check your role on the Permissions page.

## Mobile

Payment Methods is not part of the mobile app. Payment is taken in the POS, which uses the
methods enabled here.

## Related pages

- [Branches](../organization/branches.md) — where a method is switched on per location.
- [Orders](../sales/orders.md) — where a method is used.
- [Categories](categories.md) — the payment method categories.

## Not available yet

- Adding a new payment method type.
- Managing gateway keys or terminal credentials from this page.
- Switching methods per branch from this list.
