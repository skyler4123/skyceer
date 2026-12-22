---
id: console-pos
title: POS
kind: console
group: Operations
sidebar_item: null
mobile: both
audience: [employee]
permissions: permission-based
depth: quick
related: [operations, console-store-manager, sales-orders, platform-payment-methods]
last_verified: 2026-12-22
---

# POS

## What is this page for?

POS is the checkout surface: find a product, add it to the cart, take payment, and hand over
the sale. It is a full-screen console for one branch, not a sidebar page.

## Where do I find it?

Open **Operations** → **Operations**, find the POS appointment for your branch, and click
**Launch**.

The POS is also available on mobile from the **Operations** tab.

## What do I see?

- A product area with search and a catalog limit, so the cashier types instead of scrolling.
- A cart that says “Cart is empty” until the first item is added.
- The **Active Customer** slot, where the customer for the sale is attached.
- The payment area: the total, the method, the cash received, and the change. With
  **External QR** selected there is no cash amount to enter — only an instruction to confirm
  the customer paid before completing the sale.
- The branch name and the cashier for the session.

## Buttons and destinations

| Control | Exact label | What it does | Destination |
|---|---|---|---|
| Add item | a product row | Adds the product to the cart | Updates the cart in place |
| Apply discount | **Apply** | Applies the chosen discount code | Updates the total in place |
| Take payment | the payment action | Records the payment and completes the sale | Opens the receipt / clears the cart |
| Cancel sale | **Cancel** | Cancels the current sale after confirmation | Clears the cart |
| Customer | the customer slot | Attaches or changes the customer | Updates the sale in place |

## Rules and consequences

- The console is tied to the branch appointment that opened it.
- Stock is checked when items are added; a product with no available units cannot be sold.
- **Cash received is less than the total** blocks a cash sale until the amount matches or
  exceeds the total.
- Only payment methods enabled for the company and switched on for the branch are offered.
- With **External QR**, the customer pays by scanning the QR code printed in the store. The
  cashier presses **COMPLETE PAYMENT** only after the payment is confirmed outside POS (for
  example, the bank speaker announcement). External QR sales are not cash sale amounts, so
  they do not change the cash received or change due.
- A completed sale writes an order and, where the flow requires it, a receipt.
- Discount codes must be active, in date, and unused.
- POS does not refund a paid sale; refunds use the Refunds workflow. It also does not split one
  payment across methods, sell open items, or work offline.

## If something goes wrong

**“Cart is empty.”**
Add at least one product before taking payment.

**“Cash received is less than the total.”**
Enter the amount actually received; it must cover the total.

**A product is missing from the catalog.**
Check that it exists, is active, and has stock in this branch's warehouse.

**A payment method is missing.**
Enable it for the company in **Platform** → **Payment Methods**, then for this branch in
**Organization** → **Branches**.

**“Cancellation failed.”**
The sale could not be cancelled. Reload the console and check the order.

**The customer cannot be found.**
Create the customer from the **Customers** page, then return to POS.

## Why can't I see it?

Launching needs the operation's read permission and a role allowed by the console config. If the
POS row has no **Launch** button, read the reason beside it.

## Mobile

POS runs in the mobile app from the **Operations** tab, with the same catalog and checkout flow.

## Related pages

- [Operations](operations.md) — where the console is launched.
- [Store Manager](store-manager.md) — the branch day around the sales.
- [Orders](../sales/orders.md) — the records a sale writes.
- [Payment Methods](../platform/payment-methods.md) — the methods POS offers.

## Not available yet

- Offline sales.
- Splitting one payment across methods.
- Refunding a paid sale from POS.
- Selling an open item without a product record.
