---
id: console-reception
title: Reception
kind: sidebar
group: Operations
sidebar_item: null
mobile: both
audience: [employee]
permissions: permission-based
depth: quick
related: [operations, console-booking, sales-orders, organization-employees]
last_verified: 2026-12-05
---

# Reception

## What is this page for?

Reception is the front-desk console: it lists the day's appointments, checks arrivals in, tracks
who is awaiting pickup or checked out, and cancels when needed.

## Where do I find it?

Open **Operations** → **Operations**, find the Reception appointment for your branch, and click
**Launch**.

The console is also available on mobile from the **Operations** tab.

## What do I see?

- **Appointments today** for the branch, with the branch name in the header.
- Each appointment's **Arrival**, the person, and its state: **Available**, **Busy until**,
  **awaiting pickup**, or **checked out**.
- A **Carrier** field where the appointment needs one.

Reception refreshes more often than the other consoles, so arrivals appear quickly.

## Buttons and destinations

| Control | Exact label | What it does | Destination |
|---|---|---|---|
| Check in | the arrival action | Marks the appointment as arrived | Updates the row in place |
| Check out | **checked out** | Closes the visit | Updates the row in place |
| Cancel | **Cancel** | Cancels the appointment | Updates the row in place |

## Rules and consequences

- The console is branch-scoped. A branch that cannot be resolved shows “Branch not available”.
- An appointment that needs a **Carrier** cannot be completed without one.
- Checking out ends the visit; the appointment stays in the day's history.
- Cancelling frees the time for another appointment.
- The console has a manual refresh and also refreshes on its own.

## If something goes wrong

**“Branch not available.”**
The console could not resolve the branch. Check **Organization** → **Branches** and the operation
appointment.

**“Carrier is required.”**
Choose the carrier before completing the appointment.

**An appointment is missing.**
It may belong to another branch or another day. Check the branch and the date.

**The list does not update.**
Use the manual refresh. If it stays stale, reload the console.

## Why can't I see it?

Launching needs the operation's read permission and a role allowed by the console config. If the
Reception row has no **Launch** button, read the reason beside it.

## Mobile

Reception runs in the mobile app from the **Operations** tab.

## Related pages

- [Operations](operations.md) — where the console is launched.
- [Booking](booking.md) — where appointments are created.
- [Orders](../sales/orders.md) — pickup orders that arrive at the desk.
- [Employees](../organization/employees.md) — the people checking in.

## Not available yet

- Walk-in registration without an appointment.
- Printing a badge from the console.
- A queue or waiting-list view.
