---
id: faq-imports-exports
title: Imports & exports
kind: faq
source: In-app FAQ page
questions: 5
last_verified: '2026-12-15'
---

# Imports & exports

## Which tables can I import into?

Import only accepts master and reference tables: branches, brands, customer profiles and subprofiles, customers, departments, employee profiles and subprofiles, employees, facilities, products, services, suppliers, and warehouses. It deliberately excludes users, roles, policies, permission logs, platform configuration, orders, invoices, payments, credits, stock movements, documents, and money-bearing memberships. The picker and the backend share the same allowlist, and the backend re-validates every submitted table name.

## What must the CSV header look like?

Each header must be an exact table field name, such as name, email, the price field, or a category property display name, such as Skin Type Suitability. Headers are case-sensitive after trimming, a leading byte-order mark is ignored, and raw slot names such as property_string_1 are rejected. Duplicate, empty, and unknown headers fail with the full expected list. System-owned columns such as system-managed columns are excluded; the price field is the raw amount in the smallest currency unit.

## How do dry run, approval, and rollback work?

Upload the file, choose the target table and category, and run the dry run; the app validates the whole file at once and stores the header snapshot, file fingerprints, and row errors. Approval is allowed only when the last dry run passed and still matches the current category fields and the uploaded file. The import then writes the rows in batches, and rollback replays its log to remove what that run created. A failed run is terminal: roll it back and create a new import rather than retrying the same one.

## How do I export a list to CSV, and why is Export missing on some pages?

On an enabled index page, use Export in the header; the app downloads the full filtered set as CSV, not only the visible page. The button is controlled by a Platform-level allowlist, so it appears only on pages the platform has enabled, and a disabled page rejects an export request with an error. The Inventory console has its own export of the current ledger search and filter. Exports are capped by a maximum record count, and a larger request is rejected rather than truncated.

## Are exports limited?

Yes. A generic index export stops at the configured maximum record count and returns an error when the filtered set is larger; narrow the filters or export in smaller periods. The Inventory ledger export is a console-specific file and is not governed by the page allowlist, but it still builds from the current search and filter. Exports are generated from the same records the page shows, so a permission-hidden column or record is not included.
