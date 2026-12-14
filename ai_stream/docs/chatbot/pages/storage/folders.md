---
id: storage-folders
title: Folders
kind: sidebar
group: Storage
sidebar_item: Folders
mobile: web-only
audience: [employee]
permissions: permission-based
depth: quick
related: [storage-statistics, platform-documents]
last_verified: 2026-12-14
---

# Folders

## What is this page for?

Folders store files the company uploads: images, spreadsheets, PDFs. The page is a file
browser with a folder tree, drag-and-drop upload, and delete.

## Where do I find it?

Open **Storage** → **Folders** in the sidebar.

The page is web-only. It is available to anyone whose role includes reading folders; creating,
uploading, and deleting need the matching permissions.

## What do I see?

A folder tree with **Home** at the top, and a file area that says “No data” when the folder is
empty. A file shows its name and size.

Uploading is drag-and-drop: the drop zone reads “Drop files here or click to upload”.

## Buttons and destinations

| Control | Exact label | What it does | Destination |
|---|---|---|---|
| New folder | **New Folder** | Creates a folder in the current location | Updates the tree in place |
| Upload | **Upload Files** or the drop zone | Uploads one or more files | Shows them in the current folder |
| Open folder | a folder name | Opens the folder | Updates the file area |
| Back | **Home** | Returns to the top level | Updates the tree |
| Delete | **Delete** | Deletes the selected file or folder after confirmation | Removes it from the list |

## Rules and consequences

- You must be inside a folder before uploading; the page says “Select a folder before
  uploading” when you are not.
- Deleting a folder deletes what it contains. The confirmation names the target first.
- Uploads count toward the company's storage; see **Storage Statistics**.
- Folders are shared across the company, not personal.
- A failed upload leaves no partial file behind. If storage itself rejects the
  upload, the page shows “File upload failed. Please try again.” and the folder
  contains no file for that attempt — fix the problem and upload again.

## If something goes wrong

**“Select a folder before uploading.”**
Open a folder in the tree, then upload.

**“Failed to upload file.”**
The upload did not complete. Check the file size and type, then try again.

**“Failed to delete folder.”**
The folder still exists. Reload and try again; a folder in use may be protected.

**“Failed to load folder.”**
The tree did not load. Reload the page.

## Why can't I see it?

The page needs permission to read folders. If the item is missing from your sidebar, your role
does not include it. Ask the company owner to check your role on the Permissions page.

## Mobile

Folders is not part of the mobile app. Open the product in a desktop browser.

## Related pages

- [Storage Statistics](storage-statistics.md) — how much space is used.
- [Documents](../platform/documents.md) — text content with attachments.

## Not available yet

- Renaming files.
- Moving files between folders.
- Sharing a folder with a link.
