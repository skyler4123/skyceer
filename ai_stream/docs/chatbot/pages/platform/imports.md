---
id: platform-imports
title: Imports
kind: sidebar
group: Platform
sidebar_item: Imports
mobile: web-only
audience: [employee]
permissions: permission-based
depth: quick
related: [platform-categories, inventory-stock-imports, catalog-products]
last_verified: 2026-12-21
---

# Imports

## What is this page for?

Imports load records from a CSV file into the product: products, customers, employees, and
other supported tables. You choose what is being imported, download or copy the expected
headers, upload the file, check every row, and then approve the import.

Approved imports run in the background and can be undone.

## Where do I find it?

Open **Platform** → **Imports** in the sidebar.

The page is web-only. It is available to anyone whose role includes reading imports;
creating, approving, and undoing need the matching permissions.

## What do I see?

A list of imports with their name, what they import, and their status, plus an action to
open one.

The import page shows:

- **What you're importing** — the resource and its category.
- The exact **column header** list. Capital letters matter: `Name` and `name` are
  different, and property columns use the category's display names.
- **Copy headers**, which puts the header row on the clipboard for your spreadsheet.
- **Upload CSV** and **Upload & check**, which checks every row in the browser without
  saving anything.
- The check result: valid rows, **Unknown headers**, and the total.
- **Approve**, which creates the records in the background.
- **Rollback** (undo), which deletes only the records this import created.

## Buttons and destinations

| Control | Exact label | What it does | Destination |
|---|---|---|---|
| New import | **Add** | Opens the import builder | Opens a separate form page |
| Copy headers | **Copy headers** | Copies the header row to the clipboard | No page change; shows “Copied to clipboard” |
| Upload file | **Upload CSV** | Attaches the spreadsheet | Stays on the page |
| Check file | **Upload & check** | Validates every row without saving | Updates the check result in place |
| Create records | **Approve** | Starts the background import | Stays on the page; status changes |
| Undo | **Rollback** | Deletes the records this import created | Stays on the page; status changes |
| Delete | **Delete** | Removes the import record | Returns to the list |
| Back | **Back to Imports** | Returns to the list | Opens the Imports list |

## Rules and consequences

- Choose the resource and the category first. The expected columns change with that choice.
- The CSV must use the exact header names. A wrong or unknown header is reported before
  anything is imported.
- Only upload personal data you are authorised to process. The upload step warns about this,
  and the file is checked in your browser before anything is saved.
- Checking the file saves nothing. **Nothing is imported until Approve is pressed.**
- Approve creates new records; it does not update existing ones. Records you added by hand
  are not touched.
- Rollback deletes only the records this import created. It does not affect other records.
- Once approved, the import is locked: you cannot upload a new file. Roll it back or create
  a new import.
- An undone import says “This import was undone. No records from it remain.”
- The uploaded CSV counts toward the company's file storage limit of **1 GB
  (1024 MB)** in total. An upload that would go over that limit is refused with a
  storage-limit message and nothing is saved. Delete files in **Storage** →
  **Folders** to free space, then upload again. Uploading a replacement file
  frees the previous file's space first.

## If something goes wrong

**“Unknown headers.”**
The file has columns the import does not expect. Compare the header row with the expected
list; capital letters and spaces must match exactly.

**“Upload a CSV first.”**
No file is attached. Choose a file and upload it.

**“Upload and check your file first.”**
Press **Upload & check** before approving.

**“This import is not ready yet.”**
The check has not finished, or rows are still invalid. Wait for the check, fix the file, and
upload again.

**“This import is locked. Rollback to undo it or create a new import.”**
The import has already been approved. Undo it or start a new one.

**“Could not read this file.”**
The file is not a readable CSV or is not UTF-8. Re-save it as CSV and try again.

**“File would exceed the company storage limit of 1024 MB — delete some files to
free space.”**
The company's files already add up to the 1 GB limit. Delete some files in
**Storage** → **Folders**, then upload the CSV again.

**“Could not load imports.”**
The list did not load. Reload the page.

## Why can't I see it?

The page needs permission to read imports. If the item is missing from your sidebar, your
role does not include it. Approving and rolling back need their own permissions. Ask the
company owner to check your role on the Permissions page.

## Mobile

Imports is not part of the mobile app. Open the product in a desktop browser.

## Related pages

- [Categories](categories.md) — the category whose fields the file must match.
- [Stock Imports](../inventory/stock-imports.md) — a different screen for receiving stock,
  not for spreadsheets.
- [Products](../catalog/products.md) — one of the tables that can be imported.

## Not available yet

- Updating existing records by matching a key.
- Scheduling a recurring import.
- Importing from the mobile app.
