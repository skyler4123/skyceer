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
last_verified: 2026-12-21
---

# Folders

## What is this page for?

Folders store files the company uploads: images, spreadsheets, PDFs. The page is a file
browser with a folder tree, two views (Cards and List), image thumbnails, drag-and-drop
upload, and delete.

## Where do I find it?

Open **Storage** → **Folders** in the sidebar.

The page is web-only. It is available to anyone whose role includes reading folders; creating,
uploading, and deleting need the matching permissions.

## What do I see?

A folder tree with **Home** at the top, then the current folder's toolbar: its name, how many
folders and files it contains, the **Cards | List** view switch, and the Upload, New Folder and
Delete buttons.

Inside a folder, the browser shows two kinds of item:

- **Folders** appear first, as tiles or rows with a folder icon.
- **Files** follow. In **Cards**, an image shows a thumbnail of the picture; other files show an
  icon for their type (PDF, spreadsheet, text, archive, document). In **List**, every row has a
  small thumbnail or type icon plus the file name, type, size, and the date it was last changed.
- A folder with no folders and no files says “This folder is empty” and offers **Upload your
  first file”.

Files are shown 24 per page. When a folder has more, page numbers appear under the list.

Opening a file shows its details page: name, size, type, created date, **Download** and
**Delete**. When the file is an image, the page shows the picture itself above the details.

## Buttons and destinations

| Control | Exact label | What it does | Destination |
|---|---|---|---|
| Cards view | **Cards** | Shows items as tiles with image thumbnails | Repaints the current folder |
| List view | **List** | Shows items as a table with type, size and modified date | Repaints the current folder |
| Upload | **Upload Files** | Opens the file picker for one or more files | Uploads into the current folder |
| Upload by drag | drop files onto the page | Uploads the dropped files into the current folder | Shows them in the current folder |
| New folder | **New Folder** | Creates a folder in the current location | Updates the current folder |
| Open folder | a folder name | Opens the folder | Replaces the item list with that folder's contents |
| Back | **Home** or a breadcrumb name | Returns to the top level or an ancestor folder | Updates the item list |
| Page | a page number | Moves to another page of files | Loads that page of the current folder |
| Delete | **Delete** | Deletes the current folder after confirmation | Returns to the parent folder or Home |
| Empty-state upload | **Upload your first file** | Opens the file picker in an empty folder | Uploads into the current folder |

## Rules and consequences

- The chosen view is remembered in this browser: returning to Folders keeps Cards or List.
- Only files are paginated (24 per page). Folders inside the current folder are always all
  listed above the files.
- Opening a file shows its details page, where **Download** and **Delete** live. Image files
  show the picture there; PDFs and other files show only their details.
- You must be inside a folder before uploading; the page says “Select a folder before
  uploading” when you are not.
- Deleting a folder is blocked while it still contains folders or files; the confirmation names
  the target first. Delete the contents first.
- Uploads count toward the company's storage; see **Storage Statistics**.
- A company's files can total at most **1 GB (1024 MB)**. An upload that would go
  over that limit is refused, nothing is saved, and the page shows a storage-limit
  message. Delete files to free space, then upload again. Downloads and deletes
  always work.
- Folders are shared across the company, not personal.
- A failed upload leaves no partial file behind. If storage itself rejects the upload, the page
  shows “File upload failed. Please try again.” and the folder contains no file for that
  attempt — fix the problem and upload again.

## If something goes wrong

**“Select a folder before uploading.”**
Open a folder in the tree, then upload.

**“Failed to upload file.”**
The upload did not complete. Check the file size and type, then try again.

**“File would exceed the company storage limit of 1024 MB — delete some files to
free space.”**
Your company's files already add up to the 1 GB limit, and this upload would take
them over it. Delete some files in Folders, then upload again.

**“Failed to delete folder.”**
The folder still exists. Reload and try again; a folder that is not empty is protected.

**“Failed to load folder.”**
The folder did not load. Reload the page.

**An image shows a type icon instead of its thumbnail.**
The picture could not be previewed in the browser. The file itself is unaffected — open it and
download it.

## Why can't I see it?

The page needs permission to read folders. If the item is missing from your sidebar, your role
does not include it. Ask the company owner to check your role on the Permissions page.

## Mobile

Folders is not part of the mobile app. Open the product in a desktop browser.

## Related pages

- [Storage Statistics](storage-statistics.md) — how much space is used.
- [Documents](../platform/documents.md) — text content with attachments.

## Not available yet

- Previewing a PDF inside the page.
- Renaming files.
- Moving files between folders.
- Sharing a folder with a link.
- Sorting the file list by another column.
