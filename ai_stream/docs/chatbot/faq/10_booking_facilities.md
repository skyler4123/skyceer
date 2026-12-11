---
id: faq-booking-facilities
title: Booking & facilities
kind: faq
source: In-app FAQ page
questions: 8
last_verified: '2026-12-11'
---

# Booking & facilities

## What is a booking in Skyceer?

A booking is an Event with a time window, a branch, and a linked Facility; there is no separate reservation table. The event can also link a host employee, a customer, services, stock needs, and an attendee count. The Booking console shows those events as a day timeline and lets a host inspect, extend, end, or cancel one. Because it is an Event, the same record is visible in the Calendar and Events pages, not duplicated.

## How do I create a reservation?

Open Booking for the branch, then use the Instant Reservation form: enter a name, choose a real facility, optionally choose a host and search for a customer, then set the start and end times. Confirm & Lock Booking creates the event and its links in one step. You can also start from 15-Min Quick Room to prefill a short slot, or click an empty calendar slot on the Events board to open a prefilled create form.

## How does Skyceer prevent double bookings?

The Booking console checks for another non-cancelled, non-completed booking of the same facility whose time overlaps the new range. It locks the facility row during the check and refuses the save with an error that names the facility and the conflicting time. Back-to-back bookings are allowed because their ranges only touch, they do not overlap. The Calendar and Events CRUD pages are deliberately looser: they warn about an overlap but allow the save, so use the Booking console for front-desk reservations.

## Can bookings be back-to-back?

Yes. A booking that starts exactly when the previous one ends is allowed; the conflict rule is a true overlap, not a touch. This lets a room move from one meeting to the next without an artificial gap. The inspector and timeline show both bookings, and Extend will refuse if the extra 30 minutes would run into the next booking.

## How do I extend, end, or cancel a booking?

Select the booking on the timeline to open the inspector. Extend +30m moves the end time and checks the next booking; End & release marks the booking done and frees the space, ending it at the current time when it is in progress; Cancel asks for confirmation and then cancels the event. All three act on the same event the timeline shows, so the inspector and the block never tell different stories.

## Why does the timeline use 08:00–18:00, and how do I see after-hours bookings?

The 08:00–18:00 grid is a fixed, labelled day window, not your branch's real opening hours. A booking outside it is not hidden: the timeline shows a tag such as “1 booking outside this window” with the time, and clicking the tag selects that booking in the inspector. Real branch opening hours are not modelled yet, so the window is a display convenience rather than a booking restriction.

## What is the difference between Booking and the Calendar/Events pages, and why did an overlapping Event save?

The Booking console is the front-desk reservation flow: it checks conflicts, locks the facility, and blocks an overlap. Calendar and Events are the general scheduling surfaces: they show the same events, let you create any event, and follow the warn-but-allow contract. They warn when a facility or host already has something in that window, but they save unless a real validation fails. If two records must never overlap, create or move them from Booking.

## Can I create recurring bookings or take a deposit?

Not yet. The Booking console creates one reservation at a time; it does not collect a deposit or payment, and there is no recurrence rule. Create each occurrence manually, and record any money in POS if you need a payment trail. Recurring series would need a recurrence model, and deposits would need a payment step tied to the booking. Both are tracked in the backlog and this answer will change when they ship.
