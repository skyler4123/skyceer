---
id: faq-orders-invoices-refunds
title: Orders, invoices & refunds
kind: faq
source: In-app FAQ page
questions: 8
last_verified: '2026-12-09'
---

# Orders, invoices & refunds

## What is the difference between an order, an invoice, and a transaction?

An order is the commercial header: who bought what, with line items and price snapshots; its total is derived from those lines. An invoice is the money document for that order, with a payment status of unpaid, paid, or voided. A transaction is one payment attempt or receipt against the invoice, with its own method, amount, and gateway reference. In short: the order says what was sold, the invoice says how much is owed, and transactions say what was actually paid.

## What do order, payment, and fulfilment statuses mean?

They are three separate axes, so do not read one as the other. The order workflow follows the commercial lifecycle (draft, pending, confirmed, in progress, completed, cancelled, and so on). Payment lives on the invoice: unpaid, paid, or voided, derived from completed transactions. Fulfilment is about handing goods over: unfulfilled, ready, or handed over, with a channel such as walk-in, click and collect, local delivery, or phone hold. An order can be paid but not handed over, which is exactly what the Store Manager queue highlights.

## Where do I find a sale after checkout?

Open Orders from the Sales sidebar group. The list supports text search and filters, and a row opens the order detail with its lines, customer, invoice, and receipt action. Invoices has its own list if you need to find the money document directly. From POS, the Orders link in the header opens the same list, so a cashier can hand a past sale to a manager without leaving the till.

**Where to go**

- Open **Sales** → **Orders**.
- Open **Sales** → **Invoices**.

## When does an invoice become paid?

An invoice becomes paid when the sum of its completed transactions reaches or exceeds the invoice total. A pending QR transaction does not count until the gateway confirms it, and a failed or cancelled transaction never counts. The status is derived from the transactions rather than typed by a person, so it cannot drift from the money records. A voided invoice is a separate state from unpaid.

## Can I take payment outside POS?

Not through a guided payment screen today. POS is the only place where Skyceer creates the invoice, transactions, stock movement, discount consumption, and receipt in one flow. The Orders and Invoices pages let you review and correct records, but they do not offer a “take payment” button. If money was collected outside the system, record it through the supported payment flow or ask an administrator before editing transaction rows directly. A dedicated payment screen for non-POS orders is tracked in the backlog.

## How do refunds work in Skyceer?

A refund is a request record that follows your company's own refund workflow, bound to a refund category. You link it to the customer, order, invoice, transaction, product, or payment method it concerns, then move it through Submit, Review, and Approve (the default steps). The approval records who decided and when, and the refund list keeps the history. The actual money and stock reversal is a separate manual step outside the request, so approval does not move cash by itself.

**Where to go**

- Open **Sales** → **Refunds**.

## Why doesn’t a refund reverse money or stock automatically?

Skyceer treats the refund request and the money/stock reversal as different responsibilities. The request captures the reason, approval, and links to the original sale, while the actual reversal depends on how the money was collected and whether the goods can be resold. Automating it would require a gateway refund, a stock receipt, and a re-pricing decision in one transaction. Today the approval is recorded in Skyceer and a person completes the reversal; automatic reversal is tracked in the backlog.

## What are the refund types and approval steps?

A refund can be cash, product, service, or credit, which tells the team what is being returned or compensated. It is bound to a refund category, and that category owns the workflow, so different refund categories can use different approval steps. The default flow is Submit, Review, and Approve; anyone with update permission on the refund can move it, and every transition is logged. The type does not automatically move money or stock — it tells the approver what the manual follow-up must be.
