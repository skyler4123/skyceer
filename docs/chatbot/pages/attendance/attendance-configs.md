---
id: attendance-configs
title: Attendance Configs
kind: sidebar
group: Attendance
sidebar_item: Attendance Configs
mobile: web-only
audience: [employee]
permissions: permission-based
depth: quick
related: [attendance-days, attendance-config-logs, organization-branches]
last_verified: 2026-12-05
---

# Attendance Configs

## What is this page for?

An attendance config tells the product where and how an employee may check in for a branch:
the allowed radius, the Wi-Fi network, the map location, whether a photo is required, and how
conflicting rules resolve.

## Where do I find it?

Open **Attendance** → **Attendance Configs** in the sidebar.

The page is web-only. It is available to anyone whose role includes reading attendance
configs; creating and editing need the matching permissions.

## What do I see?

A filter bar with a **Branch** select and a search.

Below it, a table of configs with their branch and key settings.

The form has **Branch**, **Allowed Radius (m)**, **Allowed Wi-Fi SSID**, **Latitude**,
**Longitude**, **Require photo**, and a resolution rule for conflicting checks.

## Buttons and destinations

| Control | Exact label | What it does | Destination |
|---|---|---|---|
| Add config | **Add** | Opens the form for a new config | Opens a separate form page |
| Row name | the config | Opens the detail page | Opens the config detail page |
| Edit | pencil icon or **Edit Attendance Config** | Opens the form | Opens a separate edit page |
| Save new config | **Save Attendance Config** | Creates the config | Returns to the detail page with a message |
| Save changes | **Save Changes** | Saves the settings | Returns to the detail page with a message |
| Cancel | **Cancel** | Leaves without saving | Returns to the previous page |
| Back | **Back** | Returns to the list | Opens Attendance Configs |

## Rules and consequences

- Each config belongs to one branch.
- **Allowed Radius (m)** is how far from the branch location a check-in is accepted.
- **Allowed Wi-Fi SSID** restricts check-in to a network. Leave it blank to allow any network
  inside the radius.
- **Latitude** and **Longitude** are the branch point the radius is measured from.
- **Require photo** asks for a selfie at check-in.
- The resolution rule decides what happens when more than one rule matches.
- Changes apply to later check-ins; past attendance rows keep their recorded result.
- Every change is recorded in **Attendance Config Logs**.

## If something goes wrong

**An employee cannot check in.**
Check the radius, the map point, and the Wi-Fi name. A wrong SSID blocks check-in even inside
the radius.

**Check-in works from home.**
The radius is too wide, or the Wi-Fi rule is empty and the branch is near a home address.
Tighten the radius.

**Battery or GPS errors on mobile.**
The phone must grant location permission and find a signal. Ask the employee to enable precise
location, then try again.

**“Failed to load attendance config.”** or **“Attendance Config not found.”**
The page did not load, or the config was removed. Reload and try again.

## Why can't I see it?

The page needs permission to read attendance configs. If the item is missing from your sidebar,
your role does not include it. Ask the company owner to check your role on the Permissions
page.

## Mobile

Attendance Configs is not part of the mobile app. Open the product in a desktop browser.

## Related pages

- [Attendance Days](attendance-days.md) — the result of check-ins.
- [Attendance Config Logs](attendance-config-logs.md) — the audit trail.
- [Branches](../organization/branches.md) — the branch a config belongs to.

## Not available yet

- Geofences with more than one point.
- Per-employee radius overrides.
- A map picker for choosing coordinates.
