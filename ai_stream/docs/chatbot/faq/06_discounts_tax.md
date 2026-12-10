---
id: faq-discounts-tax
title: Discounts & tax
kind: faq
source: In-app FAQ page
questions: 8
last_verified: '2026-12-10'
---

# Discounts & tax

## What is a discount campaign vs a discount code?

A campaign is the rule: fixed amount or percentage, validity window, optional budget, and a prefix. A code is one single-use coupon generated under that campaign. The campaign decides whether a code can be applied; the code records which order, customer, employee, and invoice used it. You can pause a campaign without deleting its codes, and you can see every code's state in the campaign detail.

## How do I create a campaign and generate codes?

Open Discounts, create a campaign with its type, value, prefix, validity window, and optional budget, then choose how many codes to generate. Skyceer creates unique prefix-based codes in bulk and shows them in the campaign detail, where you can copy or export them. A code is single-use per company and cannot be reused after it is consumed. Keep the campaign active only while you want codes to be redeemable.

**Where to go**

- Open **Sales** → **Discounts**.

## What do unused, pending, used, and expired mean?

Unused means the code is available. Pending means POS reserved it on an open order but the invoice is not paid yet. Used means the invoice was paid and the code is consumed. Expired is a stored state for a code past its window; enforcement today happens when someone tries to apply the code, not by an automatic sweep. A pending code can return to unused if the order is voided or the payment is cancelled.

## Why did a code stop working?

Check the campaign first: it must be active, inside its start and end window, and under its budget. Then check the code: it must still be unused, and the order currency must match the campaign currency. A code that is pending on another open order is not available, and a code that was used cannot be applied again. If all of those look correct, confirm the order has a non-zero subtotal and that the code belongs to this company.

## What happens to a code when a sale is voided or refunded?

A reserved code is released when the order is voided, when the payment is cancelled, or when a QR payment is abandoned before confirmation. A consumed code is reverted if a paid invoice later leaves the paid state through the refund or void path, and the campaign budget is refunded at the same time. The code then becomes available again unless its campaign window or budget no longer allows it.

## Where do I set the tax rates used by POS?

Open Tax → Tax Codes and add each rate you charge. Choose whether prices using that code already include the tax or whether it is added on top. Then assign a code on each product or service page. Tax Config owns only the company default, used when an item has no code of its own. POS reads the item's code, snapshots the rate and treatment per line, and groups tax by code on the receipt, so a later rate change never rewrites an old sale.

**Where to go**

- Open **Tax** → **Tax Codes**.
- Open **Tax** → **Tax Config**.

## What is Tax Data, and which documents does it include?

Tax Data is a read-only reporting surface for the documents selected in Tax Config: sales invoices, purchases, and stock exports. It shows the period totals, the detail lists, and a Tax collected by code table built from the invoice tax snapshots. Filters use the configured date basis, excluded statuses, and branches. It is not a tax filing engine and does not calculate jurisdiction-specific rules; it helps you collect the figures your accountant needs. Change the sources in Tax Config if a document type should not appear.

**Where to go**

- Open **Tax** → **Tax Data**.

## Can different products use different tax rates?

Yes. Create each rate under Tax → Tax Codes, then assign a code to each product or service. A sale can mix rates, and each code says whether its price includes tax or tax is added on top. The company default covers items without a code. The receipt groups tax by code and keeps the snapshot it charged, even if you later edit the code.

**Where to go**

- Open **Tax** → **Tax Codes**.
