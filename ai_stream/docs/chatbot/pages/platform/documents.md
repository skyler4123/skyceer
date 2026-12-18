---
id: platform-documents
title: Documents
kind: sidebar
group: Platform
sidebar_item: Documents
mobile: web-only
audience: [employee]
permissions: permission-based
depth: quick
related: [platform-categories, storage-folders, organization-employees]
last_verified: 2026-12-18
---

# Documents

## What is this page for?

Documents are written content the company keeps: policies, procedures, handbooks,
announcements. A document has a title, a category, a body written in Markdown, and optional
attachments.

## Where do I find it?

Open **Platform** → **Documents** in the sidebar.

The page is web-only. It is available to anyone whose role includes reading documents;
creating and editing need the matching create and update permissions.

## What do I see?

A filter bar with a **Category** select, a **Status** select (Draft, Published, Archived),
and a search.

Below it, a table with **Document Name**, **Code**, **Status**, and **Category**, showing
“Untitled Document” when the name is empty.

- The document name links to its detail page.
- The edit pencil sits at the end of each row.

The detail page shows the status, **Category**, the document body, and an **Attachments**
section with the uploaded files. A draft is marked “Draft — not visible to readers”.

## Buttons and destinations

| Control | Exact label | What it does | Destination |
|---|---|---|---|
| Add document | **Add** | Opens the form for a new document | Opens a separate form page |
| Row name | the document name | Opens the document | Opens the document detail page |
| Edit | pencil icon or **Edit Document** | Opens the editor | Opens a separate edit page |
| Upload images | image file picker | Adds JPG, PNG, or GIF images to the document | Saves with the document |
| Upload files | file picker | Adds PDF, Word, Excel, text, or image files to the document | Saves with the document |
| Save | **Save Changes** | Saves the title, body, and status; new attachments are added and existing ones stay | Returns to the detail page |
| Back | **Back to Documents** | Returns to the list | Opens the Documents list |

## Rules and consequences

- A document needs a name and a category.
- The **status** decides visibility: **Draft** is not visible to readers, **Published** is,
  and **Archived** keeps it out of the active set.
- The **body** is written in Markdown. Headings, lists, links, and emphasis render on the
  detail page.
- Attachments save with the document. Images accept JPEG, PNG, and GIF; file attachments
  accept PDF, Word, Excel, text, and image files.
- Adding images or files in the editor adds them to the document; attachments already on
  the document stay attached. There is no way to remove an attachment in the editor.
- Documents cannot be deleted from this page.

## If something goes wrong

**A published document is not visible to employees.**
Check its status and its category. A draft, or a document in a category the reader cannot
see, stays hidden.

**An attachment was rejected.**
Check the file type: images must be JPEG, PNG, or GIF; files must be PDF, Word, Excel, text,
or an image.

**Formatting does not render.**
The body is Markdown. Check the syntax before saving.

**“Failed to load documents.”** or **“Document not found.”**
The page did not load, or the document was removed. Reload and try again.

**“Document not found” when saving.**
The document was deleted in another tab. Reload the list and create it again.

## Why can't I see it?

The page needs permission to read documents. If the item is missing from your sidebar, your
role does not include it. Ask the company owner to check your role on the Permissions page.

## Mobile

Documents is not part of the mobile app. Open the product in a desktop browser.

## Related pages

- [Categories](categories.md) — what a document belongs to.
- **Storage** → **Folders** — where uploaded files are stored.
- [Employees](../organization/employees.md) — the readers of a published document.

## Not available yet

- Deleting a document.
- Removing an attachment from a document.
- Version history for the body.
- Restricting a document to specific roles or employees.
- Reading documents in the mobile app.
