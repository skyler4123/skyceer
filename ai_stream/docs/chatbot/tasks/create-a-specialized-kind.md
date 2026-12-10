---
id: task-create-a-specialized-kind
title: Create a specialized kind of record
kind: task
related: [concept-dynamic-specialization, platform-categories, platform-property-mappings, platform-table-configs, sales-customers, sales-customer-profiles]
last_verified: 2026-12-10
---

# Create a specialized kind of record

## What is this task for?

Steps to create a specialized kind of an existing record — for example
students from customers: create its category, define its fields,
configure its list columns, then create records under it.

Use this when the sidebar has no screen for the kind you need, but an
existing record matches it: students and patients are customers, doctors
and teachers are employees. The kind is a new category on that record,
not a new screen. For the thinking behind it, see
[Specialized kinds of records](../concepts/dynamic-specialization.md).

## Before you start

- Creating categories, fields, table layouts, and records needs the
  matching create permissions. If a screen is missing from your sidebar,
  your role does not include it — ask the company owner to check your role
  on **Authorization** → **Permissions**.
- Decide the base record first (customers, employees, products…). The
  category's base record is fixed at creation.

## Steps

1. **Create the kind.** Open **Platform** → **Categories** and click
   **Add**. Enter the **Name** of the kind (for example Student) and
   choose the **Resource Name** — the base record it groups (for example
   Customers). Click **Save Category**. Creating a category also prepares
   its set of custom fields.
   On a record form you can also use the **New Category** link beside the
   **Category** select; it opens the same form with the base record
   already chosen.
2. **Define its fields.** Open **Platform** → **Dynamic Properties** and
   open the mapping for the new category. Click **Add Property** for each
   field the kind needs: pick its **Type** (text, whole number, decimal,
   yes/no, date and time, or choice list), enter its **Display Name**, and
   add choices if it is a choice list. Click **Save Changes** — nothing
   is saved until then.
3. **Set its list columns.** Open **Platform** → **Dynamic Tables** and
   click **Add**, then choose the new category and its property mapping
   and click **Save Table Config**. Open the config and use **Add Column**
   to show the fields people need, with **Visible**, **Search**, and
   **Filter** where they help, then **Save Changes**. This step only
   shapes the list: forms and detail pages show the fields from step 2
   even before it is done.
4. **Create records under the kind.** Open the base record's list (for
   example **Sales** → **Customers**), click **Add**, choose the new kind
   in **Category**, fill the standard fields and the **Properties**
   fields, and click **Save Customer**.
5. **Check the list.** Back on the base record's list, choose the new
   kind in the **Category** filter and click **Search**. The list now
   shows just this kind, with its own columns.

## Example: students from customers

- Category: **Student** on **Customers**.
- Fields: Student ID (text), Grade (choice list), Enrollment date
  (date and time), Scholarships (yes/no) — only the ones the school needs.
- Table: show Student ID and Grade, search by Student ID, filter by Grade.
- Records: every student is a customer record with category Student, so
  course fees can be invoiced to them like any customer.

## When a category is not enough

Use a profile when one record needs separate detail histories — for
example the same customer is both a student and a patient, with unrelated
details on each side. Create the profile in **Sales** → **Customer
Profiles** under the customer; the profile has its own category and
fields, set up the same way. Use **Sales** → **Customer Subprofiles**
when a profile needs repeating smaller records, such as one enrollment
per term.

## Rules and limits

- The base record (resource) of a category cannot be changed after
  creation. Picked the wrong one? Create a new category instead.
- A category name must be unique for its base record in the company.
- A field's type cannot be changed after saving; remove the field and
  add a new one with the new type. Removing a field hides it; records
  keep values already stored.
- There is a fixed number of field slots per type. When they run out,
  remove a field you no longer need.
- Lists are filtered by one kind at a time; there is no combined view
  across kinds, because each kind has different fields and columns.
- The new kind has no screen, login, or permissions of its own — it uses
  the base record's screens and permissions.

## If something goes wrong

**The fields on the form are wrong or missing.**
The mapping that drives the form belongs to the chosen category. Check
that you picked the new kind in **Category** and that its fields were
saved in **Dynamic Properties**.

**The new kind is missing from the filter.**
Filters only list categories for their own base record. Check the
**Resource Name** on the category in **Platform** → **Categories**.

**“All property slots are in use.”**
Every slot of that type is taken for this category. Remove a field you
no longer need, or leave the field out.

**The name is already taken.**
Another category for the same base record already uses this name in the
company. Choose a different name.

**A column is missing from the list.**
Open the kind's config in **Platform** → **Dynamic Tables** and check
**Visible** for the column, and that the list is filtered to this kind.

## Related pages

- [Specialized kinds of records](../concepts/dynamic-specialization.md) — how the pattern works and when to use profiles.
- [Categories](../pages/platform/categories.md) — where kinds are created.
- [Dynamic Properties](../pages/platform/property-mappings.md) — where fields are defined.
- [Dynamic Tables](../pages/platform/table-configs.md) — where list columns are set.
- [Customers](../pages/sales/customers.md) — where student records are created.
- [Customer Profiles](../pages/sales/customer-profiles.md) — the second layer when one record needs separate histories.
