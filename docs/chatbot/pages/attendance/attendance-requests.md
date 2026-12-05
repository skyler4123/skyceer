---
id: attendance-requests
title: Attendance Requests
kind: sidebar
group: Attendance
sidebar_item: Attendance Requests
mobile: web-only
audience: [employee]
permissions: permission-based
depth: quick
related: [attendance-days, attendance-scheduled-shifts, organization-employees, attendance-months]
last_verified: 2026-12-05
---

# Attendance Requests

## What is this page for?

An attendance request asks to correct a day: a missing check-in, a forgotten check-out, leave,
or a late arrival explanation. A manager approves or rejects it, and an approved request
updates the attendance day.

## Where do I find it?

Open **Attendance** → **Attendance Requests** in the sidebar.

The page is web-only for review. Employees can create a request from the mobile app, where it
appears under **Requests**.

## What do I see?

A filter bar with an **All** status select, a date range, and a search.

Below it, a table with **Employee**, **Date**, **Type**, **Status**, and **Actions**.

The detail page shows the requested date, type, check-in and check-out, the reason, the linked
attendance day, and **Approve** / **Reject** while the request is pending.

## Buttons and destinations

| Control | Exact label | What it does | Destination |
|---|---|---|---|
| Add request | **Add** | Opens the form for a new request | Opens a separate form page |
| Row name | the request | Opens the request detail page | Opens the request detail page |
| Approve | **Approve** | Accepts the request and updates the day | Posts the action and refreshes |
| Reject | **Reject** | Refuses the request | Posts the action and refreshes |
| Cancel | **Cancel** | Leaves the form without saving | Returns to the previous page |
| Back | **Back** | Returns to the list | Opens Attendance Requests |

## Rules and consequences

- A request needs a date, a type, and the times it is correcting.
- The reason is what the approver reads; write it clearly.
- Approving updates the attendance day. Rejecting leaves the day unchanged.
- A request applies to one day. For a range of days, submit one request per day.
- The request keeps its status after a decision; it is not deleted.
- Only pending requests show the decision buttons.

## If something goes wrong

**“Attendance request created successfully” is not shown.**
The request did not save. Check the date and times, then submit again.

**The Approve button is missing.**
The request is already decided, or your role cannot approve attendance requests.

**An approved request did not change the day.**
Open the linked attendance day. If it still shows the old value, collect the month again in
**Attendance Months**.

**“Failed to load attendance requests.”** or **“Attendance request not found.”**
The page did not load, or the request was removed. Reload and try again.

**“Attendance request approved” / “Attendance request rejected”**
These are success messages, not errors.

## Why can't I see it?

The page needs permission to read attendance requests. If the item is missing from your
sidebar, your role does not include it. Approving needs the approve permission. Ask the
company owner to check your role on the Permissions page.

## Mobile

Employees create and track their own requests in the mobile **Requests** screen. Managers
review requests on the web.

## Related pages

- [Attendance Days](attendance-days.md) — what an approved request changes.
- [Shifts](scheduled-shifts.md) — the schedule the request refers to.
- [Employees](../organization/employees.md) — who submits requests.
- [Attendance Months](attendance-months.md) — where the month is collected.

## Not available yet

- A request covering several days at once.
- Attaching a document to a request.
- Automatic approval rules.
