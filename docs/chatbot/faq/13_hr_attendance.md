---
id: faq-hr-attendance
title: 'HR: shifts & attendance'
kind: faq
source: In-app FAQ page
questions: 11
last_verified: '2026-12-05'
---

# HR: shifts & attendance

## What is a shift template vs a scheduled shift?

A shift template is a reusable definition: a name, start and end time, grace period, and unpaid break. A scheduled shift applies that template to one employee on one work date, with expected start and end times and a status. Templates let you change the shape of a shift once; scheduled shifts are the actual roster the attendance engine compares against. Editing a template does not rewrite past attendance days.

**Where to go**

- Open **Attendance** → **Shift Templates**.
- Open **Attendance** → **Shifts**.

## How do employees check in and out?

Employees check in from the mobile app's Home screen; the action creates a permanent attendance record with the time, GPS position, and device context. The check-out service exists in the platform, but the mobile screen currently exposes check-in only, so a missing check-out becomes a manager follow-up or an attendance request. Web dashboards show the resulting days and months; they are not the clock-in surface.

## Does check-in require GPS or a scheduled shift?

It depends on the branch's attendance configuration. When the geofence is enforced, a missing position fails with a location-required message, and a point outside the allowed radius fails with an outside-area message; a matching WiFi SSID can satisfy the same rule. Mobile check-in does not require a scheduled shift, so an employee without a roster row can still clock in. The web simulator uses stricter defaults and does require a shift.

## What is a geofence, and how do I configure it?

A geofence is a latitude, longitude, and allowed radius attached to a branch's attendance configuration; a check-in must be inside it or match the configured WiFi network. Open Attendance Configs, choose the branch, and set the coordinates, radius, WiFi option, and resolution strategy. The config log keeps a history of changes, which matters when an employee disputes a rejected check-in. Without a config, the branch has no geofence to enforce.

**Where to go**

- Open **Attendance** → **Attendance Configs**.

## How are late, overtime, half-day, absent, and missing-checkout calculated?

The daily attendance process pairs attendance records into work segments, deducts breaks according to the branch strategy, and compares the net minutes with the scheduled shift. It stores late minutes, overtime minutes, and a status such as present, late, half day, absent, or missing checkout. A segment with an unmatched check-in is flagged for review rather than guessed. Night shifts crossing midnight are not fully modelled yet, so keep a crossover shift's check-ins on one calendar day or resolve them manually.

## What are attendance requests, and who approves them?

An attendance request is a manual correction: an employee states the date, check-in, check-out, and reason when the clock did not capture the day correctly. A manager or administrator with attendance permission reviews it; approving creates or updates the attendance day, and rejecting leaves the original record alone. The request keeps the requester, reason, and decision, so the correction is auditable. Employees can file one from the mobile Requests screen.

**Where to go**

- Open **Attendance** → **Attendance Requests**.

## How is paid leave tracked?

Each employee has a yearly leave balance with entitled days, and leave requests store the type, status, date range, and number of days. Approved leave is excluded from the on-duty roster, and the employee's mobile Home shows the remaining balance and pending days. The balance and request rows are real records; they are not derived from attendance hours. A leave request workflow for employees to file and managers to approve from the app is still a follow-up.

## Can employees request leave in Skyceer?

Not through a leave form yet. Employees can see their paid-leave balance and pending days on mobile, and the underlying leave records exist, but there is no screen to file a new leave request or an approval inbox for managers. Until that ships, handle leave requests through your normal HR channel and keep the balance data aligned. The leave request workflow is tracked in the backlog.

## Where do employees see their own attendance?

On web, use My Profile → Attendance to open the employee's own attendance month and daily rows. On mobile, the Attendance tab shows the same month summary and daily rows read-only, with month navigation. Payroll is a separate surface behind a password gate. Managers see the company-wide Attendance Days and Attendance Months lists, which include every employee they are allowed to read.

## Why is my attendance month out of date?

Attendance months are summaries of attendance days, and the production scheduled refresh is still a gap: days can be processed, but the monthly totals are not guaranteed to be rebuilt by a nightly refresh. A new check-in or an approved request may therefore show on the day before the month catches up. The platform can be re-run to process the month, but there is no self-service refresh button. The scheduled sync is tracked in the backlog.

## Can employees check out on mobile?

Not yet. The mobile Home exposes check-in, but it does not expose check-out or a break action, even though the platform has a check-out service. A missing check-out therefore becomes an attendance request or a manager correction. This is a mobile parity gap, not a deliberate policy; it is tracked in the backlog alongside the attendance month refresh.
