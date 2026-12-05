---
id: faq-support-security-mobile
title: Support, security & mobile
kind: faq
source: In-app FAQ page
questions: 9
last_verified: '2026-12-05'
---

# Support, security & mobile

## How do I contact Skyceer support?

Open Help Center from the System group and create a ticket. Include the page or operation, what you expected, what actually happened, and the approximate time; add a screenshot or file if it helps. The ticket goes to the Skyceer support pool, and replies and status changes stay on the ticket. Use this FAQ first for how-to questions; use Help Center for a problem with your company's data or access.

**Where to go**

- Open **System** → **Help Center**.

## What are the support ticket statuses, priorities, and categories?

A support ticket moves through open, in progress, waiting for customer, resolved, closed, or cancelled; only Skyceer support changes the status, while you can reply and rate the resolution. Priority is low, medium, high, or urgent. Category is billing, technical, account, feature request, or other. Those fields help route the ticket; they do not change your company's plan or guarantee a response time.

## What is the difference between a Company Ticket and an internal Ticket?

A Company Ticket is a support conversation between your company and Skyceer, created from Help Center. An internal Ticket is an issue tracker for your own employees, created from the Sales group's Tickets page and following a category workflow. They share some workflow machinery but have different audiences, permissions, and status vocabularies. If you need Skyceer to fix an account or data problem, use Help Center; if your team needs to track a task, use Tickets.

## How do I audit permission changes?

Open Permission Logs from the Authorization group. The log records permission-related changes with the actor and time, so you can answer who granted or removed access. Roles and policies themselves show their current state; the log explains how they got there. If a change is missing, confirm the action actually went through the Permissions page rather than being changed directly in a script or console.

**Where to go**

- Open **Authorization** → **Permission Logs**.

## What can I do in the mobile app?

The Android app is an employee companion: Home shows today's shift, attendance state, monthly totals, paid-leave balance, and the latest company notice; Profile shows your own record; Attendance shows your month; Payroll is behind a password gate; Operations lists the consoles you can open. You can check in, file an attendance request, sign out, and upload an avatar. Editing company data, documents, and most management pages stay on web.

## Which operation consoles work on mobile?

POS, Booking, Reception, Store Manager, and Inventory open in the mobile shell and reuse the web console screens, so the behavior and data match the desktop version. The app's Operations tab shows the operations the employee can access, with the matching Open action. The consoles are responsive rather than separate mobile features, so very wide tables still scroll and the phone layout is denser.

## Does mobile work offline, send push notifications, or support Vietnamese?

No on all three today. The app has no offline data or sync queue, so a network drop stops the page. It has no push notification permission or push delivery; web notifications stay in the web inbox. The mobile UI is English-only, even though the web app supports English and Vietnamese. These are tracked mobile parity gaps, not settings you can enable.

## How do I switch the interface language and dark mode?

Use the language button in the header to choose English or Vietnamese; the choice is stored in the browser and the page reloads so every label is re-rendered. Use the moon/sun button for dark mode; the preference is also stored in the browser and applies before the page paints, so there is no flash. Both preferences are per browser profile, not per company account. They apply to the signed-in app, not to the public homepage copy.

## Why are times shown differently on operation pages, company pages, and admin?

Times are stored and sent as UTC, then rendered in the clock that owns the context. Operation pages use the branch or warehouse clock, because that is where the work happens; company pages use the company clock; admin pages use UTC. A receipt printed at a branch therefore shows the branch's local time even if the head office is in another time zone. If a time looks off, check the location's timezone before assuming the record is wrong.
