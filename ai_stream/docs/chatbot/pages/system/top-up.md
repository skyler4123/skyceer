---
id: system-top-up
title: Top Up
kind: sidebar
group: System
sidebar_item: Top Up
mobile: web-only
audience: [employee]
permissions: permission-based
depth: quick
related: [system-usage, system-billing, platform-payment-methods]
last_verified: 2026-12-12
---

# Top Up

## What is this page for?

Top Up buys credits for the company. You choose a credit package, choose a payment method, and
confirm. The payment then goes through the method's gateway (a QR code or a redirect,
depending on the method). Top Up sells prepaid credits only; it does not sell subscription
plans.

## Where do I find it?

Open **System** → **Top Up** in the sidebar.

The page is web-only. Any signed-in employee can open it.

## What do I see?

- **Top Up Options** — the credit packages available for the company.
- **Payment Method** — the methods enabled for the company.
- **Confirm Top Up**.

If nothing is available, the page says “No top-up options available” or “No payment methods
available”. A method that exists but cannot be used yet is shown as **Not available**.

With a QR method, a **Scan to Pay** panel appears with the code. With a redirect method, the
browser moves to the gateway page.

## Buttons and destinations

| Control | Exact label | What it does | Destination |
|---|---|---|---|
| Choose package | a top-up option | Selects the credits to buy | Stays on the page |
| Choose method | a payment method | Selects how to pay | Stays on the page |
| Confirm | **Confirm Top Up** | Starts the payment | Opens the gateway (QR or redirect) |
| Scan | **Scan to Pay** | Shows the QR code for a banking app | Stays on the page |
| Back | **Back to Billing** | Returns to billing | Opens **System** → **Billing** |

## Rules and consequences

- Choosing nothing gives a clear message: “Please select a top-up option” or “Please select a
  payment method”.
- The credits are added only after the payment succeeds. A cancelled payment adds nothing.
- Top-ups are company-wide; the credits land in the company wallet.
- The order and the transaction appear in **System** → **Billing** afterwards.
- A method marked **Not available** cannot be used for a top-up yet.
- Top Up does not sell subscription plans. A plan can only be applied by our team for now; when
  one is applied, its credits appear on **Billing** and **Usage**.
- A top-up is a one-time purchase: there is no recurring charge to cancel, and purchased
  credits are not refundable.

## If something goes wrong

**“Please select a top-up option.”**
Choose a package before confirming.

**“Please select a payment method.”**
Choose a method before confirming.

**“This payment method is not available yet.”**
The method is not ready for top-ups. Choose another method or ask the owner to configure it.

**“Top-up failed.”**
The payment did not complete and no credits were added. Try again or use another method.

**The credits are not in the wallet although the payment left the bank.**
Payments can take a moment to confirm. Check **System** → **Billing** for the order, then open
**System** → **Help Center** with the reference.

**“Failed to load top-up options.”**
The page did not load the packages. Reload it.

## Why can't I see it?

Top Up is open to every employee. If the item is missing from your sidebar, the company's
sidebar arrangement hides it; open **System** → **Billing** and use the top-up action there.

## Mobile

Top Up is not part of the mobile app. Open the product in a desktop browser.

## Related pages

- [Usage](usage.md) — where credits are spent.
- [Billing](billing.md) — the orders and transactions after a top-up.
- [Payment Methods](../platform/payment-methods.md) — which methods exist for the company.

## Not available yet

- Self-serve subscription plans; a plan can only be applied by our team for now.
- Automatic top-up when the balance is low.
- Storing a card for repeat purchases.
- Top-up from the mobile app.
