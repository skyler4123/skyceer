---
id: faq-purchases-workflows-tickets
title: Purchases, workflows & internal tickets
kind: faq
source: In-app FAQ page
questions: 9
last_verified: '2026-12-05'
---

# Purchases, workflows & internal tickets

## What is a purchase request, and how is it different from a sales order?

A purchase is money going out: an employee asks to buy goods or services for the company, and the request moves through an approval workflow. A sales order is money coming in: a customer buys from you, and the order flows through payment and fulfilment. Purchases have suppliers, needed-by dates, and line items; sales orders have customers, invoices, and stock reservations. Both use line items with price snapshots, but they are separate records with separate permissions.

## What are the default purchase steps?

Each purchase category starts with a workflow named after the category, with four steps: Submit, Manager Approval, Buy, and Complete. A new purchase binds to its category's workflow and starts at Submit with a pending status. Approving a step moves the pointer forward; approving the last step completes the purchase. Your company can edit the step names and order in Workflows, and different purchase categories can use different flows.

## Who can approve, reject, or rework a step?

Anyone with update permission on the purchase can move it, regardless of step name. There are no per-step roles: the step names describe the intent, while your permission rules decide access. Rejecting ends the workflow as cancelled; rework sends the record back to an earlier step you choose. The approval log records the actor, outcome, note, and the step it moved from and to, so a step name is never the only evidence of who approved.

## Where can I see the audit trail?

Open the purchase and use its workflow history. Every transition writes a step log with the actor, the outcome (submitted, approved, rejected, or rework), the note, and the from/to steps. The purchase detail also shows the current step and the line items, so you can reconstruct both what was approved and what was bought. Internal tickets keep the same kind of workflow log plus a ticket-specific log for assignment and lifecycle events.

## What happens when a purchase is completed?

The final workflow approval triggers the stock bridge: Skyceer creates a received Stock Import and add rows in the destination warehouse ledger, so on hand increases through the normal stock services rather than a direct write. The purchase must have a destination warehouse and at least one line with a product for the bridge to land goods. The purchase then shows as completed, and the stock import is visible in the warehouse's inbound history.

## Why didn’t stock increase after final approval?

Check four things: the purchase is really on its final step and completed, it has a destination warehouse, at least one line has a product, and the stock bridge has not already run for that line. A purchase with only free-text items or no warehouse can complete without creating stock. If the goods were received in a different warehouse, the increase is there, not in the warehouse you are looking at. The purchase detail and the warehouse inbound list are the two places to compare.

## How do I edit a workflow, and why is it bound to a category?

Open Workflows, choose the workflow, and edit its name or step list; each category owns exactly one workflow. The category is the bridge because it already owns the record's fields and table layout: one category means one consistent process. Records keep their current step and audit history, while the workflow definition changes for the category. Use rework or a new record when a live item must follow a different path.

**Where to go**

- Open **Platform** → **Workflows**.

## What is an internal Ticket?

An internal Ticket is an employee issue tracker inside your company: an IT request, a maintenance problem, an internal approval, or a task that needs an owner. It belongs to a category, follows that category's ticket workflow, and supports an assignee, comments, and a lifecycle log. It is not a support ticket to Skyceer; for that, use the Help Center. The two share workflow machinery but serve different audiences.

## How do suppliers fit into purchases?

A supplier is a company-scoped record you can attach to a purchase, set as a product's default supplier, and use when the Inventory console creates a reorder. It keeps purchasing history tied to a real party instead of a free-text name. Suppliers do not log in and do not receive a portal in this version; they are reference data for your team. If a supplier is missing at reorder time, Skyceer falls back to the product default or asks you to pick one.

**Where to go**

- Open **Inventory** → **Suppliers**.
