---
id: faq-notifications-documents-storage
title: Notifications, documents & storage
kind: faq
source: In-app FAQ page
questions: 8
last_verified: '2026-12-20'
---

# Notifications, documents & storage

## What are notifications, and who creates them?

Notifications are in-app messages: an operational alert, a system event, or a direct message to one employee. In v1 they are created by the app services and background jobs, not composed by a person in a form. Each notification can target a tag audience or one direct recipient, and the bell shows the unread count in real time. The inbox only shows what the employee is subscribed to or directly addressed.

## What are notification tags and subscriptions?

A notification tag is a topic such as Imports, Attendance, or a specific operation. A tag appointment attaches a notification to that topic, and an employee's subscription decides whether the tag's messages appear in their inbox. Direct-recipient notifications bypass tags and always reach the named employee. Use tags for broadcasts and direct recipients for one-person alerts such as a host or parcel notice.

## How do I mark notifications read?

Open a notification and it is marked read for you; the inbox also offers Mark all read. Read state is stored per employee, so one person reading a broadcast does not mark it read for everyone. The bell badge is the unread count for your subscriptions and direct messages, and it refreshes on navigation and through the notification socket. There is no email or mobile push copy of the same message.

## What is a Document, and how does it reach employees?

A Document is a company-scoped policy, guide, notice, or announcement with a markdown body and optional attachments. You assign it to employees through document-employee appointments, so the same document appears in their document list. A published announcement also appears on the mobile Home as the latest company notice. Documents do not send email; the employee sees them in the app.

**Where to go**

- Open **Platform** → **Documents**.

## What do document draft/published/archived mean?

Draft is work in progress and is not the default view for employees. Published is visible to the assigned employees and can surface on mobile as an announcement. Archived is kept for history but removed from the active reading list. The documents index defaults to published unless you choose another status, so an unpublished draft can look missing until you change the filter.

## What are Folders and StoredFiles?

Folders are company-wide containers, and a root folder acts like a bucket; files live inside a folder, never at the root. A stored file keeps the file, its size, extension, file type, and an optional link to a record such as an invoice or purchase. You can upload, download, and delete files with the normal folder permissions. Folder names are unique within the same parent, and a folder cannot be deleted while it contains files or child folders.

**Where to go**

- Open **Storage** → **Folders**.

## Which file types and sizes are allowed, and why can’t I delete a folder?

Images can be up to 10 MB; PDFs and Office files up to 20 MB; text and CSV up to 5 MB; archives up to 50 MB. The file type must be on the allowlist, so renaming an unsupported file does not make it uploadable. A folder with any file or child folder is protected from deletion to keep the storage audit honest; empty it first, then delete it. Deleting a file removes its stored data in the background.

## Is storage billed or quota-limited?

Yes, storage is billed by the day, but there is no company quota or versioning. The first 250 MB is free. Once a day the app counts your stored files and deducts 100 credits for each GB above the free 250 MB, rounded down to whole credits — so 510 MB in storage costs 25 credits per day. The deduction uses plan credits first, then promo credits, then main credits, and it appears on the Usage page. Per-file size limits and the file-type allowlist still apply, and the storage statistics numbers are kept for an hour, so they can lag after an upload or deletion.
