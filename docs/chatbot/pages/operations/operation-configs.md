---
id: operations-operation-configs
title: Operation Configs
kind: sidebar
group: Operations
sidebar_item: Operation Configs
mobile: web-only
audience: [employee]
permissions: permission-based
depth: quick
related: [operations, console-pos, console-booking, console-inventory]
last_verified: 2026-12-05
---

# Operation Configs

## What is this page for?

Operation Configs holds the settings each working console uses: which locations run it, who may
work it, and the behaviour specific to that operation.

## Where do I find it?

Open **Operations** → **Operation Configs** in the sidebar.

The page is web-only. It is available to anyone whose role includes reading operations; editing
needs the update permission.

## What do I see?

A list of operation configs, one per operation type: **POS**, **Booking**, **Inventory**,
**Reception**, and **Store Manager**.

The config page shows the settings for that operation and the locations it applies to.

## Buttons and destinations

| Control | Exact label | What it does | Destination |
|---|---|---|---|
| Open config | the operation name | Opens its settings | Opens the config page |
| Edit | **Edit** | Opens the settings form | Opens the edit page |
| Save | **Save Changes** | Saves the configuration | Returns with a message |
| Back | **Back** | Returns to the list | Opens Operation Configs |

## Rules and consequences

- A config belongs to one operation type and applies to the company's locations.
- Changing who may work a console changes what **Launch** allows on **Operations**.
- Disabling a location's appointment stops that console there; the data is not deleted.
- Settings here do not change past transactions; they apply to new work.
- Only the owner-level update permission changes a config; reading is enough to review it.

## If something goes wrong

**A console cannot be launched.**
Check the config and the appointment status for that location. A disabled appointment or an
excluded role blocks the launch.

**An employee does not see a console.**
Check the role gate in the config and the employee's role.

**“Failed to load operation config.”**
The page did not load. Reload it.

## Why can't I see it?

The page needs permission to read operations. If the item is missing from your sidebar, your
role does not include it. Ask the company owner to check your role on the Permissions page.

## Mobile

Operation Configs is not part of the mobile app. Open the product in a desktop browser.

## Related pages

- [Operations](operations.md) — where consoles are launched.
- [POS](pos.md), [Booking](booking.md), [Reception](reception.md),
  [Inventory](inventory-console.md), [Store Manager](store-manager.md) — the consoles.

## Not available yet

- Per-branch behaviour overrides in one screen.
- Copying a config between companies.
- A test launch from the config page.
