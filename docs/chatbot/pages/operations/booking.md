---
id: console-booking
title: Booking
kind: sidebar
group: Operations
sidebar_item: null
mobile: both
audience: [employee]
permissions: permission-based
depth: quick
related: [operations, organization-facilities, calendar-events, console-reception]
last_verified: 2026-12-05
---

# Booking

## What is this page for?

Booking is the console for reserving spaces: rooms, courts, desks, treatment areas. It shows a
day of bookings per space, lets you create a reservation, extend it, end it early, or cancel it.

## Where do I find it?

Open **Operations** → **Operations**, find the Booking appointment for your branch, and click
**Launch**.

The console is also available on mobile from the **Operations** tab.

## What do I see?

- A day view with **Bookings** for the selected day and **All spaces** as the default filter.
- Each space with its state: **Available all day**, **Busy until**, or booked for a window.
- The booking's **Attendees** and the host.
- A notice when a booking falls outside the console's working window.

## Buttons and destinations

| Control | Exact label | What it does | Destination |
|---|---|---|---|
| Create | the reservation action | Creates a booking for a space and time | Updates the day view |
| Extend | the extend action | Moves the end time later | Updates the booking |
| End | the end action | Closes the booking early | Updates the booking |
| Cancel | **Cancel** | Cancels the booking | Updates the day view |
| Filter | space filter | Shows one space or all spaces | Updates the day view |

## Rules and consequences

- A booking needs a space, a start, an end, and a host; attendees are optional.
- Two bookings for the same space cannot overlap.
- A space comes from **Organization** → **Facilities**. A facility assigned to another branch is
  not offered here.
- The console lists facilities for the branch plus facilities with no branch, ordered by name, up
  to 100.
- Cancelling frees the slot. Ending a booking early also frees the remaining time.
- A booking outside the working window is flagged; it is not silently refused.

## If something goes wrong

**A space is missing.**
Check the facility's branch and that it is active. A facility on another branch is not listed.

**“bookings outside this window.”**
The booking starts or ends outside the console's day window. Adjust the time or extend the
window.

**A slot cannot be booked.**
The space is already booked for an overlapping time. Choose another slot or space.

**The booking time is wrong.**
The console uses the branch clock. Check the branch timezone.

**“Booking operations console” does not open.**
The appointment is inactive or your role is not allowed. Check **Operations** for the reason.

## Why can't I see it?

Launching needs the operation's read permission and a role allowed by the console config. If the
Booking row has no **Launch** button, read the reason beside it.

## Mobile

Booking runs in the mobile app from the **Operations** tab with the same day view.

## Related pages

- [Operations](operations.md) — where the console is launched.
- [Facilities](../organization/facilities.md) — the spaces that can be booked.
- [Events](../calendar/events.md) — scheduled activities that can fill a space.
- [Reception](reception.md) — the desk that checks arrivals in.

## Not available yet

- Recurring bookings.
- Booking several spaces in one reservation.
- Deposits or prepayment from the console.
