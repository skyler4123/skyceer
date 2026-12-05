---
id: calendar-events
title: Events
kind: sidebar
group: Schedule
sidebar_item: Events
mobile: web-only
audience: [employee]
permissions: permission-based
depth: quick
related: [calendar, calendar-event-configs, organization-facilities, inventory-stocks]
last_verified: 2026-12-05
---

# Events

## What is this page for?

An event is a scheduled activity with a start and end, a branch, customers, employees, and
optional stock. Events are what the calendar displays; their rules come from the event
config for their type.

## Where do I find it?

Open **Schedule** → **Events** in the sidebar.

The page is web-only. It is available to anyone whose role includes reading events; creating
and editing need the matching permissions.

## What do I see?

A filter bar with a **Category** select, a **Branch** select, and a search.

Below it, a table of events.

The event detail page shows **Start At**, **End At**, **Category**, **Type**, **Branch**, the
category fields under **Properties**, **Customers**, **Employees**, a **Warnings** section
when the event conflicts with something, and any stock lines added to the event.

## Buttons and destinations

| Control | Exact label | What it does | Destination |
|---|---|---|---|
| Add event | **Add** | Opens the form for a new event | Opens a separate form page |
| Row name | the event name | Opens the event detail page | Opens the event detail page |
| Edit | pencil icon or **Edit Event** | Opens the edit form | Opens a separate edit page |
| Add stock | **Add stock** | Adds a stock line to the event | Updates the form in place |
| Choose customers | customer checklist | Links customers to the event | Saves with the event |
| Choose employees | employee checklist | Links employees to the event | Saves with the event |
| Save | **Save Changes** | Saves the event | Returns to the detail page |
| Back | **Back to Events** | Returns to the list | Opens the Events list |

## Rules and consequences

- An event needs a start and an end, a branch, a category, and a type.
- The start must come before the end.
- The event config for its type decides whether it holds stock, creates an order, and runs
  the facility and host checks.
- **Warnings** appear when the event conflicts with a booking or another event, or when the
  host or facility is double-booked. They are warnings, not always blockers.
- Stock lines hold inventory for the event according to the config's hold rules.
- Events cannot be deleted from this page.

## If something goes wrong

**A warning says the facility or host is double-booked.**
Open the booking or the other event and change the time or the resource. The warning clears
when the conflict does.

**“Insufficient stock to hold.”**
The event asks for more units than are free. Lower the quantity, release a hold, or receive
stock first.

**The event has no order.**
Check the event config: **Create Order** must be on for the event type.

**“Event not found.”** or **“Failed to load event.”**
The event was removed, or the page did not load. Go back to the list.

**“Failed to load events.”**
The list did not load. Reload the page.

## Why can't I see it?

The page needs permission to read events. If the item is missing from your sidebar, your role
does not include it. Creating and editing need their own permissions. Ask the company owner
to check your role on the Permissions page.

## Mobile

Events is not part of the mobile app. Open the product in a desktop browser.

## Related pages

- [Calendar](calendar.md) — the schedule view of these events.
- [Event Configs](event-configs.md) — the rules applied to an event type.
- [Facilities](../organization/facilities.md) — the spaces an event can reserve.
- [Stocks](../inventory/stocks.md) — the quantities an event can hold.

## Not available yet

- Deleting an event.
- Recurring events.
- Inviting customers by email from the event page.
- Creating events from the mobile app.
