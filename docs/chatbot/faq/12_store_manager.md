---
id: faq-store-manager
title: Store Manager
kind: faq
source: In-app FAQ page
questions: 8
last_verified: '2026-12-05'
---

# Store Manager

## What does Store Manager show?

Store Manager is the branch command screen for one retail day. It answers four questions at a glance: how much have we sold, what still has to be handed to a customer, what is nearly empty on the shelf, and who is working. It also holds the shift close and the shelf replenishment actions, while payment, void, and warehouse counting stay on POS and Inventory.

## How are gross sales, cashiers, and on-duty staff calculated?

Gross sales is the sum of paid invoice totals for the branch's calendar day, including tax and order-level adjustments; the comparison uses the same formula for the previous day and stays blank when yesterday had no sales. Cashiers are the distinct employees credited with at least one paid order that day. On duty counts employees checked in on a scheduled shift covering now, excluding approved leave; the shift chip names the real scheduled shift or says none is scheduled.

## How do I mark an order ready and hand it over?

Use the fulfilment queue on Store Manager: filter by all open, click and collect, local delivery, or completed, and search by order code, customer, channel, or status. Mark ready stores the fulfilment status ready; Hand over stores handed over with a timestamp and removes the order from the open queue. The completed tab keeps what was handed over for the selected day. The queue loads 50 rows at a time from the server, so search works on the whole day's set, not only the visible page.

## Why can’t I hand over an unpaid order?

Handover means goods leave the branch, so Skyceer requires the invoice to be paid first. An unpaid order stays in the queue and can be marked ready, but the hand-over action will not complete until payment is recorded. Take the payment in POS, then return to the queue and hand it over. This prevents stock leaving without a matching payment and keeps gross sales and handed-over orders consistent.

## How does shelf replenishment create a transfer or purchase?

The Shelf replenishment table lists branch stock rows at or below their reorder point, with the warehouse availability beside each one. The floor action opens a sheet where you enter a quantity and choose a source warehouse for a transfer or a supplier for a purchase, then confirm explicitly. Skyceer creates the document once and shows its code in the Stage column; pressing the action again opens that same document instead of creating a duplicate.

## How do I close a shift, and how is variance calculated?

Choose Close shift (today only), enter the opening float and the counted cash, and review the sheet: sales by tender, order count, discounts, tax, expected cash, still to hand over, shelf rows short, and checked-in staff. Expected cash is the float plus cash received minus change given; variance is counted cash minus expected cash and is computed, not typed. Save and close stores one close per branch and business date, and Print prints only the sheet.

## Can I view or edit a past shift close?

You can view a saved past close read-only by choosing the date; the only action is View close report. You cannot edit it, because it is a stored snapshot of the shift's money and staffing. If a past date has no saved close, the shelf area says no snapshot was saved instead of pretending today's stock is history. Current-day close can be saved again if you need to correct it before the day ends.

## Why is there no footfall sensor?

Skyceer has no door-sensor integration, so it does not invent visitors, conversion, or dwell time. Store Manager shows one honest line: No door sensor, followed by the real count of distinct customers with a paid order that day. That buyer count is useful, but it is not the same as everyone who walked in. A sensor integration would be a hardware and data-ingestion project, tracked in the backlog.
