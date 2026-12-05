---
id: settings-analytics-config
title: Analytics Config
kind: sidebar
group: Settings
sidebar_item: Analytics Config
mobile: web-only
audience: [employee]
permissions: permission-based
depth: quick
related: [general-analytics, settings-dashboard-config, settings-company]
last_verified: 2026-12-05
---

# Analytics Config

## What is this page for?

This page chooses which blocks appear on the company analytics page. Unchecking a block
hides it for everyone in the company, but its settings are kept, so re-checking it brings
the block back unchanged.

## Where do I find it?

Open **Settings** → **Analytics Config** in the sidebar.

The page is web-only. It needs permission to read invoices, because analytics shows
financial figures. **Only the company owner can save**.

## What do I see?

A card titled **Analytics configuration** with the note “Choose which blocks appear on
your company analytics page.”

A checklist of blocks:

- Key pillars
- Secondary metrics
- Revenue vs tracked cost
- Revenue mix
- Top products & services
- Customer cohorts
- Inventory velocity
- Workforce
- Top customers by lifetime value

A note explains that blocks are stacked full-width on the analytics page, and that
unchecked blocks are hidden but keep their settings.

## Buttons and destinations

| Control | Exact label | What it does | Destination |
|---|---|---|---|
| Back | **Back to analytics** | Returns to the analytics page | Opens the company analytics page |
| Toggle block | each block checkbox | Shows or hides that block | Stays on the page until saved |
| Save | **Save changes** | Saves the visible blocks for the company | Stays on the page and shows a success message |

## Rules and consequences

- The layout is company-wide, not per employee. A change affects every analytics page in
  the company.
- Nothing is saved until **Save changes** is pressed.
- Hiding a block does not delete any data. The block returns with its previous state when
  it is checked again.
- Blocks are always stacked full-width, in the fixed order shown on the analytics page.
- Opening the page needs invoice visibility; saving needs the company owner. A manager
  who can read invoices may open it, but the save is refused.

## If something goes wrong

**“You are not authorized to perform this action.”**
You are not the company owner, so the save was refused. Ask the owner to change the
layout.

**“Failed to load analytics configuration.”**
The page did not load. Reload it. If it keeps failing, open **System** → **Help Center**.

**“Failed to update analytics configuration.”**
The save did not complete and the layout is unchanged. Reload and try again.

**A block is missing from the analytics page.**
Check that its box is ticked on this page and press **Save changes**.

## Why can't I see it?

The page needs invoice visibility, which the company owner controls through roles and
permissions. If the item is missing from your sidebar, your role does not include
invoices. Ask the company owner to check your role.

## Mobile

Analytics Config is not part of the mobile app. Open the product in a desktop browser.

## Related pages

- **General** → **Analytics** — the page these settings control.
- [Dashboard Config](dashboard-config.md) — the same idea for the dashboard.
- [Company](company.md) — the company profile.

## Not available yet

- Reordering or resizing blocks.
- A different analytics layout per employee.
- Previewing the analytics page inside the configuration page.
