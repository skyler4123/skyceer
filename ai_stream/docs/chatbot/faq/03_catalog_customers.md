---
id: faq-catalog-customers
title: Catalog, categories & customers
kind: faq
source: In-app FAQ page
questions: 8
last_verified: '2026-12-10'
---

# Catalog, categories & customers

## What is the difference between a product and a service?

A product is a physical or stocked item: it has stock rows per warehouse, can be received, transferred, adjusted, and consumed by a sale. A service is work you sell without a stock ledger: a consultation, treatment, repair, or rental, priced in the catalog and sold through POS or a booking. Both can be searched, categorized, and given dynamic properties, but only products appear in the warehouse ledger and stock counts.

## How do price and cost affect sales and margin reports?

Price is what the customer pays; it is stored on the product or service and used by POS and order lines. Cost is what the item costs you; it is optional, but it is the input for gross profit, margin, and cost coverage in Dashboard and Analytics. When costs are missing, margin is shown as blank rather than zero, and the cost-coverage indicator explains how much of the revenue has known cost. Filling costs for your best-selling items gives the most useful margin picture first.

## What is a category, and why does every record need one?

A category is a node that classifies records of one resource: products, services, customers, employees, branches, and others. It owns two things that make the record usable: the dynamic property mapping (which extra fields mean what) and the table configuration (which columns and filters the list shows). A record without a category would have no defined extra fields and no list layout, so Skyceer requires one. The same category cannot be reused across different resources.

## How do dynamic properties let me add my own fields?

Each category has a property mapping: a list of typed extra fields. You choose the meaning and the type — text, whole number, decimal, yes/no, or date and time — and Skyceer assigns the field automatically. Two categories of the same resource can therefore show different fields without a database change. The available fields are finite, and blank values are allowed; the type rule is enforced on save.

**Where to go**

- Open **Platform** → **Dynamic Properties**.

## How do I choose the columns and filters in a list?

The list layout is owned by the category's table configuration. Open Dynamic Tables, choose the category and resource, then set which standard and dynamic columns are visible, their order, and which columns can be searched or filtered. The index page always opens on the first category unless you switch it, so make sure that first category has data and a useful layout. Table Config Logs keep a history of changes if a column disappears unexpectedly.

**Where to go**

- Open **Platform** → **Dynamic Tables**.
- Open **Platform** → **Table Config Logs**.

## What is the difference between inactive, archived, and deleted?

Inactive means the record still exists but should not be used in new work; it stays visible where history needs it. Archived means the record is kept for reference and is normally out of the active lists. Deleted is a soft delete: the record is hidden from normal views, but its history and links are retained for audit. None of these is a hard database delete, so a deleted product or customer can still appear on an old order or invoice. Use the lifecycle status that matches the intent, not the most dramatic one.

## What is a customer, and when does it need a User login?

A customer is the person or organisation you sell to; it belongs to your company and anchors orders, invoices, bookings, and visit records. Most customers never need a login: a walk-in can be created at POS with just a name, and a cashier can sell without attaching anyone. Link a customer to a User only when that person must sign in to a customer-facing surface or when your process needs the login identity. A customer without a login is still a full customer for reporting and history.

## What are customer profiles and subprofiles?

Profiles and subprofiles are extension buckets for per-domain customer details that should not bloat the base customer record. A profile belongs to one customer, and a subprofile belongs to one profile; both are full dynamic resources with their own categories, custom fields, table layouts, and search. Use them for things like a second persona, a household member, a check-up history, or a site-specific detail. They are not duplicates of the customer and do not replace the customer's core name, contact, or order history.

**Where to go**

- Open **Sales** → **Customer Profiles**.
- Open **Sales** → **Customer Subprofiles**.
