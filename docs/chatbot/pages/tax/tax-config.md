---
id: tax-config
title: Tax Config
kind: sidebar
group: Tax
sidebar_item: Tax Config
mobile: web-only
audience: [owner]
permissions: owner-only
depth: quick
related: [tax-codes, tax-data]
last_verified: 2026-12-05
---

# Tax Config

## What is this page for?

Tax Config holds two things: the default tax code used when a product or service has
none of its own, and the rules that decide which records Tax Data reads — which sources,
which date, which statuses, and which branches.

Change it here when the default rate changes or when the tax review should include or
skip a set of records.

## Where do I find it?

Open **Tax** → **Tax Config** in the sidebar.

The page is web-only and **owner-only**. Only the company owner can open or save it.

## What do I see?

A **Default tax code** section with a select listing the company's tax codes. Choosing
one shows it as “Unassigned items use: name (rate%, included)”. The empty option reads
“No default — unassigned items are sold untaxed”.

- When no default is set, a warning says products and services without their own code
  will be sold untaxed.
- When the company has no tax codes at all, the section says so and offers **Add tax
  code**.
- **Manage tax codes** links to the Tax Codes page.

Below that:

- **Date Basis** — Created At or Updated At. It decides which date the Tax Data period
  filters on.
- Three checkboxes: **Include invoices**, **Include purchases**, **Include stock
  exports**.
- Four text fields, each taking a comma-separated list: **Excluded invoice statuses**,
  **Excluded purchase statuses**, **Stock export business types**, and **Branch IDs**
  (blank means all branches).
- **Save Config**.

## Buttons and destinations

| Control | Exact label | What it does | Destination |
|---|---|---|---|
| Default code | **Default tax code** select | Sets the rate used by items without their own code | Stays on the page until saved |
| Date basis | **Created At** or **Updated At** | Chooses which date the Tax Data period uses | Stays on the page until saved |
| Include source | **Include invoices**, **Include purchases**, **Include stock exports** | Adds or removes a source from Tax Data | Stays on the page until saved |
| Manage codes | **Manage tax codes** | Opens the tax code list | Opens **Tax** → **Tax Codes** |
| Add code | **Add tax code** | Opens the tax code list to create a rate | Opens **Tax** → **Tax Codes** |
| Save | **Save Config** | Saves every setting on the page | Reloads the page with a success message |

## Rules and consequences

- The config is per company. There is one, and this page edits it.
- The default tax code applies only to products and services that have no code of their
  own. Each item can still override it.
- Leaving the default empty means unassigned items are sold untaxed. The page warns
  about this.
- Only the sources switched on are read by Tax Data. Turning off invoices removes them
  from the summaries, the tax breakdown, and the exports.
- The date basis changes the period meaning: by Created At, a record counts in the period
  it was created; by Updated At, it counts in the period it was last changed.
- Status lists skip matching records. A status that is not excluded is included.
- Branch IDs limit the review to those branches. Blank means every branch.
- Nothing saves until **Save Config** is pressed. The page reloads after saving.

## If something goes wrong

**“No default is set. Products and services without their own code will be sold
untaxed.”**
This is a warning, not an error. Choose a default code if unassigned items should be
taxed.

**“No tax codes yet. Add your first rate, then choose it here as the default.”**
The company has no tax codes. Open **Tax** → **Tax Codes** and add one first.

**“Failed to update tax config.”**
The save did not complete, so the previous settings remain. Reload the page, re-enter the
values, and save again. If it keeps failing, open **System** → **Help Center**.

**“Failed to load tax config.”**
The page did not load. Reload it.

**Tax Data does not show the records you expect.**
Check this page first: the source switch, the date basis, the excluded statuses, and the
branch IDs all narrow the review.

**A branch filter does not work as expected.**
The **Branch IDs** field takes raw branch identifiers, not names. Leave it blank to
include every branch.

## Why can't I see it?

Tax Config is owner-only. If you are signed in as anything other than the company owner,
the item is not in your sidebar and the page is not available. Ask the owner to change
the default or the reporting rules.

## Mobile

Tax Config is not part of the mobile app. Open the product in a desktop browser.

## Related pages

- [Tax Codes](tax-codes.md) — the rates offered in the default select.
- [Tax Data](tax-data.md) — the review screen these settings control.

## Not available yet

- Choosing branches from a list; the field takes comma-separated branch identifiers.
- Choosing statuses from a list; the status fields take comma-separated names.
- Saving automatically as you change a field.
- Separate configurations per branch or per report.
