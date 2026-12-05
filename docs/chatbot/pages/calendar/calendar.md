---
id: calendar
title: Calendar
kind: sidebar
group: Schedule
sidebar_item: Calendar
mobile: web-only
audience: [employee]
permissions: permission-based
depth: quick
related: [calendar-events, calendar-event-configs, organization-facilities]
last_verified: 2026-12-05
---

# Calendar

## What is this page for?

The calendar shows scheduled events in a day, week, or month view, so a team can see what is
happening at a branch and when. Clicking an event opens it.

## Where do I find it?

Open **Schedule** → **Calendar** in the sidebar.

The page is web-only. It needs permission to read events.

## What do I see?

A calendar with three views: **Day**, **Week**, and **Month**. Each event shows its time and
title, and the selected date range fills the grid.

The calendar does not create events. Creating and editing happen in **Schedule** → **Events**.

## Buttons and destinations

| Control | Exact label | What it does | Destination |
|---|---|---|---|
| View | **Day** | Switches to one day | Updates the view in place |
| View | **Week** | Switches to one week | Updates the view in place |
| View | **Month** | Switches to one month | Updates the view in place |
| Event | an event block | Opens the event | Opens the event detail page |

## Rules and consequences

- The calendar is read-only. It reflects the events that exist; it does not create them.
- Events appear at their start time, using the branch clock when the event belongs to a
  branch and the company clock otherwise.
- An event that is rejected or cancelled still keeps its record; check its status on the
  detail page.
- The view you pick is not saved; reopening the calendar starts from the default view.

## If something goes wrong

**“Failed to load events.”**
The calendar did not load. Reload the page. If it keeps failing, open **System** → **Help
Center**.

**An event is missing.**
It may be outside the visible range, or it may have been deleted. Switch to **Month** and
check the date.

**An event is at the wrong time.**
Times follow the branch or company clock. Check the event's **Start At** and its branch.

## Why can't I see it?

The page needs permission to read events. If the item is missing from your sidebar, your role
does not include it. Ask the company owner to check your role on the Permissions page.

## Mobile

The calendar is not part of the mobile app. Events appear in the mobile **Home** summary when
they are relevant to the signed-in employee.

## Related pages

- [Events](events.md) — create and edit what the calendar shows.
- [Event Configs](event-configs.md) — the rules an event type follows.
- [Facilities](../organization/facilities.md) — the spaces an event can use.

## Not available yet

- Creating an event by clicking an empty slot.
- Dragging an event to a new time.
- A calendar for a single employee.
