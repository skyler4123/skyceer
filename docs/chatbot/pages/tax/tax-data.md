---
id: tax-data
title: Tax Data
kind: sidebar
group: Tax
sidebar_item: Tax Data
mobile: web-only
audience: [employee]
permissions: permission-based
depth: quick
related: [tax-codes, tax-config, sales-invoices]
last_verified: 2026-12-05
---

# Tax Data

## What is this page for?

Tax Data is the review screen used to prepare tax reporting. It collects the tax
recorded on paid sales, purchases, and stock issues for a period, shows how much tax
each code produced, and lets you export the underlying records as a CSV.

It reads records; it does not calculate or file tax.

## Where do I find it?

Open **Tax** → **Tax Data** in the sidebar.

The page is web-only. It needs permission to read at least one of the three sources:
invoices, purchases, or stock exports. Each tab has its own permission, so you may see
the page but only some of its tabs.

## What do I see?

Three summary cards: **Invoices** (a count and a total), **Purchases** (a count and a
total), and **Stock Exports** (a count and a quantity).

A **Tax collected by code** table with **Tax**, **Rate**, **Price treatment**,
**Taxable**, and **Tax** columns. Price treatment reads **Included in price** or
**Added on top**. When nothing was recorded in the period, the card says “No tax
recorded in this period.”

A period bar with **From** and **To** dates, an **Apply** button, and **Export CSV**.
The dates default to the current month.

Below that, three tabs:

- **Sales / Output** — invoices for the period.
- **Purchases / Input** — purchases for the period.
- **COGS / Stock Issues** — stock exports for the period.

The tab table has no column headings. The values appear in a fixed order:

- Sales / Output: invoice code, created at, payment status, and the price as a raw
  number.
- Purchases / Input: purchase code, name, created at, workflow status, total price.
- COGS / Stock Issues: export code, name, created at, business type, quantity.

## Buttons and destinations

| Control | Exact label | What it does | Destination |
|---|---|---|---|
| Page help | info icon | Opens the help panel for this page | Opens a panel; no page change |
| Apply period | **Apply** | Reloads the page for the chosen dates | Reloads the page with the dates in the address bar |
| Export | **Export CSV** | Downloads the visible tab's records for the period | Downloads a CSV file; no page change |
| Tab | **Sales / Output** | Shows invoices for the period | Reloads the page on that tab |
| Tab | **Purchases / Input** | Shows purchases for the period | Reloads the page on that tab |
| Tab | **COGS / Stock Issues** | Shows stock exports for the period | Reloads the page on that tab |

## Rules and consequences

- The period applies to the summary, the tax breakdown, the tabs, and the export. All
  four always use the same dates.
- Switching a tab reloads the page and keeps the chosen dates in the address bar.
- The tab you open needs its own permission. Without invoice access, the page opens on
  Sales / Output and shows an error; switch to a tab your role allows.
- The tax breakdown groups the period's tax by code, with the rate, whether tax was
  included in the price, the taxable amount, and the tax amount.
- The export contains only the records of the current tab and period. Its file name
  includes the tab and both dates.
- Only the first 20 records of a tab are shown, and there is no paging control. The
  export uses the same limited set.

## If something goes wrong

**“No records to export.”**
The current tab has nothing for the period. Change the dates or the tab, then export
again.

**“Failed to load tax data.”**
The summary did not load. Reload the page. If it keeps failing, open **System** →
**Help Center**.

**A tab is empty although you expect records.**
Check the period first; the default is the current month. Then check the tab permission
with the company owner — each tab needs its own read access.

**The totals do not match your accounting.**
Tax Data only includes the sources switched on in **Tax** → **Tax Config**, and it skips
the statuses excluded there. Review that configuration before treating a difference as a
bug.

## Why can't I see it?

The page needs permission to read invoices, purchases, or stock exports. If the item is
missing from your sidebar, your role has none of the three. Ask the company owner to
check your role on the Permissions page.

## Mobile

Tax Data is not part of the mobile app. Open the product in a desktop browser.

## Related pages

- [Tax Codes](tax-codes.md) — the rates that appear in the breakdown.
- [Tax Config](tax-config.md) — which sources and statuses the period includes.
- **Sales** → **Invoices** — the records behind the Sales / Output tab.

## Not available yet

- Paging past the first 20 records of a tab.
- Column headings on the tab tables.
- Choosing a standard reporting period (month, quarter, year) instead of typing dates.
- Filing or submitting a tax return.
