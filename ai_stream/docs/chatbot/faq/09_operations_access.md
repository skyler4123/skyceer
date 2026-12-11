---
id: faq-operations-access
title: Operations & console access
kind: faq
source: In-app FAQ page
questions: 7
last_verified: '2026-12-11'
---

# Operations & console access

## What are Operations, and why are there five?

Operations are full-screen working surfaces keyed by purpose, not by industry or job title: POS for taking money, Booking for reserving spaces, Inventory for warehouse stock, Reception for the front desk, and Store Manager for the branch day. A hotel and a clinic use the same five consoles; their categories, fields, locations, and permissions make the difference. That is why there is no separate “hotel mode” or “clinic mode” to configure.

## What is the difference between an operation, its config, and a location appointment?

An operation is the company-level definition of one console, such as POS. Its config is the company-wide settings, mainly the access roles. A branch or warehouse appointment switches that operation on at one location and can narrow the roles locally. The operation config is copied to each location when it is saved, so a location starts from the company settings and may then override them until the next company-wide save. Local roles can only narrow access, never widen it.

## Which operations does a new branch or warehouse get?

Every company receives the full catalog. A new branch gets appointments for the branch-scoped operations (POS, Booking, Reception, and Store Manager), and a new warehouse gets the warehouse-scoped Inventory operation. All appointments start active, so a location can work immediately; disable the ones that location does not use. If a location is missing a console, check the appointment status and the role gate before assuming the operation was never created.

## How do I turn an operation off at one location?

Open Operations, find the row for that operation and location, and edit the appointment. Set the status to Inactive and save. The launch icon becomes disabled with a reason, and nobody can open that console at that location until it is active again. This is per location by design; turning an operation off for the whole company means repeating the change for each appointment.

## How do I control which roles can open a console?

Set the company-wide roles on the operation config, then narrow them on each location appointment if needed. An empty role list at the operation level means all company roles; at the location level, an empty list inherits the operation roles. The effective roles are the intersection of both levels, and launching also requires the normal permission check for the operation. If someone still cannot open a console, check the operation appointment status and their role, not only the role list.

## What happens when I save the company-wide config?

Saving the operation config copies its settings — mainly the access roles — onto every branch and warehouse location. Any local override is replaced by the company value, and the edit page warns you before you save. The locations then keep the new company baseline until someone edits one again. If you need a location-specific exception, save the company config first, then edit that location.

## Why can’t I add a new operation type, and why is a console missing?

The catalog is fixed at five operation types, and there is no create action in the UI. Adding one would require new server and screen development, pre-created assignments for every existing branch or warehouse, and a role gate — not just a new row. A console can appear missing for a simpler reason: the location assignment is inactive, the employee's role is not allowed, or the assignment was never created for that location. The Operations list and the launch tooltip distinguish those cases.
