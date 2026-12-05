---
id: mobile-home
title: Home (mobile)
kind: mobile
group: Mobile
sidebar_item: null
mobile: mobile-only
audience: [employee]
permissions: permission-based
depth: quick
related: [mobile-attendance, mobile-operations, mobile-profile]
last_verified: 2026-12-05
---

# Home (mobile)

## What is this page for?

The mobile **Home** tab is the employee's starting point: the company, today's shift, branch
check-in, quick actions, and recent activity.

## Where do I find it?

Open the mobile app and sign in. **Home** is the first of the five tabs.

## What do I see?

- The company name and any **Company Notice**.
- Today's shift, or “No shift scheduled today”, with **Next Shift** when one is coming.
- **Branch check-in**, which asks for your location (**Locating…** while it finds it).
- Quick actions: **Profile**, **Attendance**, and **Requests**.
- Recent activity, or “No activity yet.”, and events such as **Paid Leave**.

## Buttons and destinations

| Control | Exact label | What it does | Destination |
|---|---|---|---|
| Check in | the branch check-in action | Records attendance at the branch | Updates the day in place |
| Profile | **Profile** | Opens your record | Opens the **Profile** tab |
| Requests | **Requests** | Opens your attendance requests | Opens the request screen |
| Attendance | **Attendance** | Opens your month | Opens the **Attendance** tab |
| Operations | **Operations** | Opens the console list | Opens the **Operations** tab |

## Rules and consequences

- Check-in needs location permission. Without it the app shows: “Location permission is required
  to check in. Allow precise location for Skyceer in your device settings.”
- If the location cannot be found in time: “Could not get your location in time. Try again.”
- If location is unavailable in the app, it says so and suggests filing an attendance request
  instead.
- The branch config decides the allowed radius, Wi-Fi, and whether a photo is required.
- A check-in outside the branch radius is refused; use an attendance request.

## If something goes wrong

**“Location permission is required to check in.”**
Enable precise location for Skyceer in the device settings, then try again.

**“Could not get your location in time. Try again.”**
Move to an open area and retry. If it keeps failing, file an attendance request.

**“Location is not available in this app. File an attendance request instead.”**
The build cannot use location. Use **Requests**.

**No shift today.**
Nothing is scheduled; check with your manager.

## Why can't I see it?

The tab bar is built from your persona after sign-in. A staff sign-in shows the staff tabs instead
of the employee tabs.

## Mobile

This is a mobile-only screen. The web has no equivalent page; the web dashboard is a different
view.

## Related pages

- [Attendance (mobile)](attendance.md) — your month.
- [Profile (mobile)](profile.md) — your record.
- [Operations (mobile)](operations.md) — the consoles.

## Not available yet

- Checking in without location permission.
- Viewing another employee's day.
- A mobile web version of this page.
