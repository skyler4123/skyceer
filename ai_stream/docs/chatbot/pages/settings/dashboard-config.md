---
id: settings-dashboard-config
title: Dashboard Config
kind: sidebar
group: Settings
sidebar_item: Dashboard Config
mobile: web-only
audience: [employee]
permissions: permission-based
depth: quick
related: [general-dashboard, settings-analytics-config, settings-company]
last_verified: 2026-12-05
---

# Dashboard Config

## What is this page for?

This page chooses which blocks appear on the company dashboard. Unchecking a block hides
it for everyone in the company, but its settings are kept, so re-checking it brings the
block back unchanged.

## Where do I find it?

Open **Settings** → **Dashboard Config** in the sidebar.

The page is web-only. Any signed-in employee can open it; **only the company owner can
save**.

## What do I see?

A card titled **Dashboard configuration** with the note “Choose which blocks appear on
your company dashboard.”

A checklist of blocks:

- Company details
- Key metrics
- Revenue & orders
- Sales channels
- Needs attention
- Recent orders
- Top customers
- Staff today
- Upcoming events
- Company wallet

A note explains that blocks are stacked full-width on the dashboard, and that unchecked
blocks are hidden but keep their settings.

## Buttons and destinations

| Control | Exact label | What it does | Destination |
|---|---|---|---|
| Back | **Back to dashboard** | Returns to the dashboard | Opens the company dashboard |
| Toggle block | each block checkbox | Shows or hides that block | Stays on the page until saved |
| Save | **Save changes** | Saves the visible blocks for the company | Stays on the page and shows a success message |

## Rules and consequences

- The layout is company-wide, not per employee. A change affects every dashboard in the
  company.
- Nothing is saved until **Save changes** is pressed.
- Hiding a block does not delete its data. The block returns with its previous state when
  it is checked again.
- Blocks are always stacked full-width, in the fixed order shown on the dashboard.
- Only the owner can save. Other roles can open the page and see the current choice, but
  the save is refused.

## If something goes wrong

**“You are not authorized to perform this action.”**
You are not the company owner, so the save was refused. Ask the owner to change the
layout.

**“Failed to load dashboard configuration.”**
The page did not load. Reload it. If it keeps failing, open **System** → **Help Center**.

**“Failed to update dashboard configuration.”**
The save did not complete and the layout is unchanged. Reload and try again.

**A block is missing from the dashboard.**
Check that its box is ticked on this page and press **Save changes**.

## Why can't I see it?

If the item is missing from your sidebar, open **General** → **Dashboard** and use the
**Config** button in its header. Saving still requires the company owner.

## Mobile

Dashboard Config is not part of the mobile app. Open the product in a desktop browser.

## Related pages

- **General** → **Dashboard** — the page these settings control.
- [Analytics Config](analytics-config.md) — the same idea for the analytics page.
- [Company](company.md) — the company profile.

## Not available yet

- Reordering or resizing blocks.
- A different dashboard layout per employee.
- Previewing the dashboard inside the configuration page.
