---
id: notification-tags
title: Notification Tags
kind: sidebar
group: Notification
sidebar_item: Notification Tags
mobile: web-only
audience: [employee]
permissions: permission-based
depth: quick
related: [notification-notifications, authorization-roles, organization-employees]
last_verified: 2026-12-05
---

# Notification Tags

## What is this page for?

A notification tag is an audience label. Notifications are sent to tags, and people
subscribe to the tags they care about. Roles create their own tags automatically (for
example “All Cashier”), and you can add custom tags for other audiences.

## Where do I find it?

Open **Notification** → **Notification Tags** in the sidebar.

The page is web-only. It is available to anyone whose role includes reading notification
tags; creating and editing need the matching permissions.

## What do I see?

A table with **Name**, **Description**, a **Custom** badge, and **Actions**.

- The tag name links to its detail page.
- The edit pencil sits at the end of each row.
- A tag that belongs to a role is shown with its role name in the form “All <role>”.

The detail page shows the tag name, its description, and whether it is custom.

## Buttons and destinations

| Control | Exact label | What it does | Destination |
|---|---|---|---|
| Add tag | **Add** | Opens the form for a new tag | Opens a separate form page |
| Row name | the tag name | Opens the tag detail page | Opens the tag detail page |
| Edit | pencil icon or **Edit Tag** | Opens the edit form | Opens a separate edit page |
| Save new tag | **Save Notification Tag** | Creates the tag | Returns to the detail page with a message |
| Save changes | **Save Changes** | Saves the name and description | Returns to the detail page with a message |
| Delete | **Delete** | Deletes the tag after confirmation | Returns to the list with “Notification tag deleted.” |
| Back | **Back to Notification Tags** | Returns to the list | Opens the Notification Tags list |

## Rules and consequences

- A tag name is required, must be unique inside the company, and can be at most 255
  characters.
- Tags created for a role are managed by the role: renaming the role renames its tag, and
  deleting the role removes the tag and its subscriptions.
- Deleting a tag removes the audience. Notifications already sent stay in the history, but
  nobody receives that audience any more.
- Some tags are protected. Deleting one is refused with a message and the tag stays.
- A custom tag is a free audience you can attach to notifications without tying it to a
  role.

## If something goes wrong

**“Name has already been taken.”**
Another tag in the company already uses that name.

**“Name can't be blank.”**
Enter a name before saving.

**The delete is refused.**
The tag is protected because it belongs to a role or a system audience. Change the role
instead, or leave the tag in place.

**A notification reached the wrong people.**
Check the tags attached to the notification and the tags the employees subscribe to. The
audience is the union of the tags, not the role alone.

**“Failed to load notification tags.”** or **“Notification tag not found.”**
The page did not load, or the tag was removed. Reload and try again.

## Why can't I see it?

The page needs permission to read notification tags. If the item is missing from your
sidebar, your role does not include it. Ask the company owner to check your role on the
Permissions page.

## Mobile

Notification Tags is not part of the mobile app. Open the product in a desktop browser.

## Related pages

- [Notifications](notifications.md) — the messages sent to these tags.
- [Roles](../authorization/roles.md) — the roles that own automatic tags.
- [Employees](../organization/employees.md) — who subscribes to a tag.

## Not available yet

- Editing a role's automatic tag here; rename the role instead.
- Seeing a member count per tag.
- Sending a test notification to a tag.
