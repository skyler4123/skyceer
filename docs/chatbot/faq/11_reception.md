---
id: faq-reception
title: Reception
kind: faq
source: In-app FAQ page
questions: 8
last_verified: '2026-12-09'
---

# Reception

## What does Reception track?

Reception answers one question at a glance: who is inside, who is waiting, and who is still expected. It tracks guest visits, held parcels, room readiness, today's non-visit appointments, and the receptionist's scheduled shift. It refreshes every 20 seconds without losing your form or filter, and every count comes from a real record rather than a decorative label.

## What counts as a visitor, and why don’t all bookings appear?

A visitor is an Event marked as a reception visit and linked to a Customer. A facility booking without a guest is not a visitor, even if it occupies a room, because there is nobody at the front desk to check in. Those bookings appear in the Appointments panel instead of the visitor queue, so the lobby count stays honest. If a guest is missing, attach a customer to the visit rather than changing the booking type.

## How do walk-in check-in and pre-registration differ?

Walk-in check-in is for someone standing at the desk now: name and visitor company are required, while host, room, and VIP are optional, and the visit starts in the lobby. Pre-registration is for a future guest: you choose a branch-local date, start time, and optional end time, and the visit starts as Expected. Pre-registration allows a room overlap because it is a plan, not a locked reservation; use Booking when the room must be conflict-checked.

## What do Expected, Lobby, Inside, and Departed mean?

Expected means the visit is pending or draft and should start today. Lobby means the guest has arrived and is confirmed but has not gone inside. Inside means the visit is in progress; Departed means it is completed. The actions follow the same order: They've arrived moves Expected to Lobby, Mark inside moves Lobby to Inside, Check out moves Inside to Departed, and Reopen brings a departed visit back inside when it was closed too early.

## How do I notify a host and print a visitor badge?

On a lobby or inside visitor card, choose Notify host. Skyceer creates one direct in-app notification for that host and records the time; choosing Notify again creates another notification. If the visit has no host, the action is inert and says there is nobody to notify. Print visitor badge opens the browser print dialog with only that visit's badge, containing company, visitor name and company, host, room, branch, time, and reference. There is no label-printer integration.

## How do I log, notify, and hand over a parcel?

Choose Log delivery, enter the carrier, the recipient employee, and a short item summary, then save; the parcel appears under Parcels held. Notify sends one direct in-app notification to the recipient and records the time; Mark picked up completes the parcel and removes it from the held count. Parcels are Events with a parcel marker, so they have a real record and an audit trail. There is no locker assignment or waybill scan in this version.

## How is room readiness calculated?

Reception counts room-like facilities and checks their current and next events. A room is ready when it has no visit or facility event occupying it now; the Rooms card shows ready over all room-like facilities for the branch. The Appointments panel lists today's non-visit facility events separately, so a booked room can be busy without appearing as a visitor. Facilities without a room-like category are not counted in the readiness card.

## Why doesn’t Reception send SMS, email, or push?

Reception notifications are in-app only: one direct notification to the host or parcel recipient, visible in their Skyceer inbox. Skyceer does not send SMS, email, or mobile push, and it does not call or broadcast to a PA system. This keeps the feature honest: the bell and the inbox are the delivery channel, and the card records when the notification was sent. External delivery channels are tracked in the backlog.
