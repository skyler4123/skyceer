---
id: operations
title: Operations
kind: sidebar
group: Operations
sidebar_item: Operations
mobile: web-only
audience: [employee]
permissions: permission-based
depth: quick
related: [operations-operation-configs, console-pos, console-inventory, console-booking]
last_verified: 2026-12-05
---

# Operations

## What is this page for?

Operations is the launch pad for the working consoles. Each company gets five operations —
POS, Booking, Inventory, Reception, and Store Manager — and each branch or warehouse receives
the ones that apply to it. From here you see those appointments and launch a console.

## Where do I find it?

Open **Operations** → **Operations** in the sidebar.

On mobile, the **Operations** tab lists the same consoles.

## What do I see?

A short explanation that each operation is available at your branches and warehouses, then a
list of appointments. Each appointment shows the operation, the branch or warehouse, its
status, and a **Launch** action.

An appointment that cannot be launched shows a reason instead of the button, for example an
inactive appointment or a role that is not allowed to work that console.

## Buttons and destinations

| Control | Exact label | What it does | Destination |
|---|---|---|---|
| Launch | **Launch** | Opens the console for that location | Opens POS, Booking, Inventory, Reception, or Store Manager |
| Settings | edit action | Opens the operation settings for that location | Opens the appointment settings |
| Page help | info button | Opens the help panel | Opens a panel; no page change |

## Rules and consequences

- A console belongs to a location. The same operation at another branch is a different
  appointment.
- Launching needs the read permission for operations for your role.
- An inactive appointment cannot be launched. Enable it in the location's operation settings.
- A role that is not allowed for the console cannot launch it; the button is replaced by the
  reason.
- New branches and warehouses receive appointments automatically, so a new location can work
  immediately.
- The console is a full-screen work area. Use the browser back button or the console's own exit
  to return here.

## If something goes wrong

**A console has no Launch button.**
Hover or read the reason beside it: the appointment may be inactive, the location may not be
set up, or your role may not be allowed.

**“Branch not available.”**
The console needs an active branch. Check **Organization** → **Branches**.

**The console opens but is empty.**
It is scoped to one location. Check that the branch or warehouse has stock, orders, or
appointments to work with.

**A new branch has no console.**
New locations receive appointments automatically. Reload **Operations**; if it is still
missing, check the location's status.

## Why can't I see it?

The page needs permission to read operations. If the item is missing from your sidebar, your
role does not include it. Ask the company owner to check your role on the Permissions page.

## Mobile

The **Operations** tab lists the consoles available to the signed-in employee and opens the
mobile version of each console.

## Related pages

- [Operation Configs](operation-configs.md) — settings per operation.
- [POS](pos.md) — taking money.
- [Booking](booking.md) — reserving spaces.
- [Reception](reception.md) — the front desk.
- [Inventory](inventory-console.md) — warehouse stock.
- [Store Manager](store-manager.md) — the branch day.

## Not available yet

- Launching a console for a different location from the same row.
- A per-employee favourite console.
- Creating a new operation type.
