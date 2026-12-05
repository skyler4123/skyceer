---
id: calendar-event-configs
title: Event Configs
kind: sidebar
group: Schedule
sidebar_item: Event Configs
mobile: web-only
audience: [employee]
permissions: permission-based
depth: quick
related: [calendar-events, calendar-event-config-logs, calendar]
last_verified: 2026-12-05
---

# Event Configs

## What is this page for?

An event config is the rule set for a kind of event. It decides whether the event holds
stock, creates an order, and runs the facility and host checks. Every event type should have
a config; the event picks up its rules from here.

## Where do I find it?

Open **Schedule** → **Event Configs** in the sidebar.

The page is web-only. It is available to anyone whose role includes reading event configs;
creating and editing need the matching permissions.

## What do I see?

A table of configs, each linked to its detail page.

The detail page shows the flags for that config:

- **Hold Stock** — the event reserves stock lines.
- **Strict Hold** — the hold blocks the stock until the event is done.
- **Create Order** — the event produces an order.
- **Facility Check** — the event checks facility availability.
- **Host Check** — the event checks host availability.

A value of True or False is shown for each.

## Buttons and destinations

| Control | Exact label | What it does | Destination |
|---|---|---|---|
| Add config | **Add** | Opens the form for a new config | Opens a separate form page |
| Row name | the config name | Opens the config detail page | Opens the config detail page |
| Edit | pencil icon or **Edit Event Config** | Opens the form | Opens a separate edit page |
| Save new config | **Save Event Config** | Creates the config | Returns to the detail page with a message |
| Save changes | **Save Changes** | Saves the flags | Returns to the detail page with a message |
| Back | **Back to Event Configs** | Returns to the list | Opens the Event Configs list |

## Rules and consequences

- Each flag changes what happens when an event of that type is saved.
- **Strict Hold** is stronger than **Hold Stock**: it keeps the units unavailable until the
  event is finished, not just while it is scheduled.
- **Create Order** means the event writes an order; turning it off stops that.
- **Facility Check** and **Host Check** produce the warnings on the event when the space or
  the person is already booked.
- Changes apply to events saved after the change; existing events keep the rules they were
  created with.
- Every change is recorded in **Event Config Logs**.
- Configs cannot be deleted from this page.

## If something goes wrong

**An event does not hold stock although you expect it to.**
Check **Hold Stock** in the event's config. The config is chosen by the event type.

**An event has no order.**
Check **Create Order**. The order is created when the event is saved, not retroactively.

**Warnings do not appear for a double booking.**
Check **Facility Check** and **Host Check**. If both are off, the product does not compare
the event against other bookings.

**“Event Config not found.”** or **“Failed to load event config.”**
The config was removed, or the page did not load. Go back to the list.

## Why can't I see it?

The page needs permission to read event configs. If the item is missing from your sidebar,
your role does not include it. Ask the company owner to check your role on the Permissions
page.

## Mobile

Event Configs is not part of the mobile app. Open the product in a desktop browser.

## Related pages

- [Events](events.md) — the events these rules apply to.
- [Event Config Logs](event-config-logs.md) — the audit trail of changes.
- [Calendar](calendar.md) — the schedule view.

## Not available yet

- Deleting a config.
- A per-branch override of a config.
- Testing a config against a sample event before saving.
