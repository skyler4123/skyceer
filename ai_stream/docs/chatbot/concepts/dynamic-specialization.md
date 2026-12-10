---
id: concept-dynamic-specialization
title: Specialized kinds of records
kind: concept
related: [task-create-a-specialized-kind, platform-categories, platform-property-mappings, platform-table-configs, sales-customers, sales-customer-profiles]
last_verified: 2026-12-10
---

# Specialized kinds of records

## What is this concept for?

How a specialized kind is built from a standard record: a category on an
existing resource adds its own fields and columns; a profile or subprofile
adds a deeper layer for separate histories.

There is no separate screen for every kind of record. A student, a patient,
and a wholesale buyer are all customers; a doctor and a cashier are both
employees. What makes them different kinds is the category they belong to,
the custom fields that category carries, and the columns its list shows.

## The pattern

A specialized kind is built in four layers, each owned by one screen:

1. **Category** — the kind itself. A category belongs to one base record
   (customers, employees, products, and so on) and groups its records.
   Records of different kinds share one list screen and are told apart by
   the category filter.
2. **Custom fields** — defined for that category in **Dynamic
   Properties**. You pick what the data means (text, whole number,
   decimal, yes/no, date and time, choice list) and give it a display
   name. The fields appear under **Properties** on the record form and
   detail page.
3. **List columns** — **Dynamic Tables** decides which columns the list
   shows for that category, and which of them can be searched or filtered.
   Column names come from the custom fields, so rename a field in
   Dynamic Properties, not here.
4. **Records** — created on the base record's own screen (for example
   **Sales** → **Customers**) with the new category chosen. From then on
   the record behaves like any other record of that base type: orders,
   invoices, and profiles can point at it.

## Choose the base record

Pick the existing record that the new kind really is:

| The new kind is… | Specialize this base record | Its records live under |
|---|---|---|
| A person or business you serve, sell to, or bill — a student, a patient, a member, a client | Customers | **Sales** → **Customers** |
| A person who works in the company — a doctor, a teacher, a cashier | Employees | **Organization** → **Employees** |
| A thing you sell or keep in stock | Products | **Catalog** → **Products** |
| A bookable offer | Services | **Catalog** → **Services** |
| A place you operate | Branches | **Organization** → **Branches** |
| A stock location | Warehouses | **Inventory** → **Warehouses** |

If none of these match, the kind may be a profile instead (below), or it
may not be a record type the product has yet.

## Three ways to specialize

1. **A kind of record** — new category on the base record. Use this when
   the new kind is simply a different type of the same record, with its
   own extra fields: students among customers, VIP or wholesale kinds of
   customers, a cosmetics kind of product. This is the common case.
2. **A second layer under one record** — a **profile**. Use this when one
   record needs separate detail histories that must not be mixed: the
   same customer is both a student and a patient, and each side keeps its
   own details. A profile belongs to exactly one customer (or employee)
   and has its own category and custom fields, so profiles are themselves
   specialized the same way, in **Sales** → **Customer Profiles**.
3. **A third level under a profile** — a **subprofile**. Use this when a
   profile needs its own smaller, repeating records: one enrollment per
   term, one visit or case at a time. Subprofiles live in
   **Sales** → **Customer Subprofiles** and belong to one profile.

Rule of thumb: kind → category; separate histories → profile; repeating
records inside a history → subprofile.

## What each part owns

- **Categories** owns the kind and which base record it groups. The base
  record is fixed when the category is created and cannot be changed
  after — a kind created for the wrong base record needs a new category.
- **Dynamic Properties** owns the custom fields: display names, types,
  and choices. One category has one set of fields.
- **Dynamic Tables** owns the list layout for the kind: visible columns,
  search, and filters. It never changes the data itself.
- **The record screen** owns the values people type in. Orders, invoices,
  and profiles point at the base record, so a specialized kind keeps
  working everywhere the base record works.

## Rules and limits

- A category name must be unique for its base record in the company.
- The category decides which custom fields appear; lists have no
  “all kinds” view, because each kind shows different fields and columns.
  Filter the list by the kind instead.
- There is a fixed number of field slots per type for each category. When
  they run out, the editor says the slots are in use — remove a field you
  no longer need, or accept the limit.
- A field's type cannot be changed after it is saved. Remove the field
  and add a new one with the new type.
- Nothing is saved until you save: adding or renaming a field only
  changes the form.
- Removing a field hides it from forms and lists; records keep the values
  they already stored.
- A specialized record has no page, login, or permissions of its own. It
  uses the base record's screens and permissions.

## Related pages

- [Create a specialized kind of record](../tasks/create-a-specialized-kind.md) — the step-by-step recipe.
- [Categories](../pages/platform/categories.md) — where kinds are created.
- [Dynamic Properties](../pages/platform/property-mappings.md) — where a kind's fields are defined.
- [Dynamic Tables](../pages/platform/table-configs.md) — where a kind's list columns are set.
- [Customers](../pages/sales/customers.md) — the base record behind students and patients.
- [Customer Profiles](../pages/sales/customer-profiles.md) — the second-layer records.
