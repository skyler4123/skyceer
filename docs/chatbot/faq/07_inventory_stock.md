---
id: faq-inventory-stock
title: Inventory & stock
kind: faq
source: In-app FAQ page
questions: 10
last_verified: '2026-12-05'
---

# Inventory & stock

## What do on hand, reserved, and available mean?

On hand is the physical quantity recorded for one product in one warehouse. Reserved is the quantity already promised to an unpaid order or an active event hold. Available is on hand minus reserved, never shown below zero. Sales and transfers can only use available quantity, so a product can show stock and still refuse to sell if the rest is reserved. A stock row is always per warehouse and product; there is no single company-wide on-hand number.

## Why is stock tracked per warehouse instead of per branch?

A branch is where you sell; a warehouse is where goods physically sit. One branch can be served by several warehouses, and one warehouse can serve several branches, so a single branch-level quantity would be ambiguous. Keeping stock per warehouse lets every import, export, transfer, adjustment, and count name a real source and destination. The branch sees availability through the stock chosen for selling, but the ledger stays in the warehouse.

## How do I receive stock?

Receiving stock creates a Stock Import and an add row in the warehouse ledger; it does not edit the quantity directly. Open the Inventory console for the warehouse, choose Receive, search for the item, enter the quantity, and optionally choose the supplier and put-away location. Posting the receipt raises on hand immediately and the document appears under Inbound.

1. Open Operations → Inventory for the warehouse.
2. Select Receive and search for the item.
3. Enter the quantity, supplier, location, and note.
4. Select Post receipt.

**Where to go**

- Open **Operations** → **Operations**.

## How do I transfer stock, or export it out of the company?

Open Transfer out in the Inventory console and choose a mode. Another warehouse asks for the destination and starts a two-phase transfer: the source available quantity drops immediately as a hold, and the destination on hand rises only when someone marks it received. Leaving the company asks for a reference note and records an export, which removes the goods from the source ledger. Both modes create a document you can find under Outbound.

## How do I correct stock with a reason?

Use Adjust on a stock row, enter the new on-hand number, and choose a reason: Count correction, Damage, Found, or Other. Add a note when the reason needs context. Skyceer sets on hand to the new number, leaves reserved untouched, and blocks a value below the reserved quantity with a named error. The adjustment is stored as a document, so the correction has an audit trail instead of silently changing a number.

## What is the reorder point, and what does Reorder create?

The reorder point is the level where a row becomes Low: an active ReorderRule's minimum plus safety stock, or the company default of 10 when no rule exists. Reorder appears on Low and Out rows. It creates or reuses one open purchase draft for that product and warehouse, with the shortfall as the default quantity, and approval/receipt continue on the purchase screens. Pressing the action again opens the same draft instead of creating duplicates.

## How does a cycle count work, and what happens to variance?

Start a count from the Inventory console; only one count can be open per warehouse. The sheet shows the expected on hand for each row and lets you enter the counted quantity, with a live variance. Save progress keeps the session across a refresh. Submit posts one adjustment per line whose counted number differs, with reason Count; a zero-variance submit still records that the count happened, and any row that would fall below reserved is skipped with a named error.

## What do In stock, Low, and Out mean?

Out means available is zero or below. Low means available is at or below the row's reorder point. In stock means available is above the reorder point. The status uses available, not on hand, so a row with stock but many reservations can still be Low or Out. The filter counts use the same threshold expression as the rows, so the tab number and the visible rows agree.

## Why can’t I delete a stock row that has reservations?

A stock row with pending reservations is referenced by an unpaid order or an active event hold; deleting it would leave that commitment without a source. Skyceer therefore blocks the delete while pendings exist. Release or complete the related orders/events, or adjust the row only after the reservations clear. If the row is simply no longer used, set it inactive or archive it instead of deleting it.

## Why are BOM, zones, pallets, and RFID not available?

Skyceer deliberately models stock as quantity per product per warehouse, with a ledger-driven movement path. Bills of material, zone utilization, pallets, cartons, dock doors, and RFID would each add a different capacity or tracking model that the current inventory domain does not have. Rather than show invented percentages or fake rack numbers, the Inventory console shows only real rows, locations, and documents. These capabilities are tracked in the backlog and would be a separate inventory expansion, not a cosmetic toggle.
