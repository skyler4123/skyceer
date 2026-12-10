---
id: my-profile-payroll
title: Payroll (My Profile)
kind: sidebar
group: My Profile
sidebar_item: Payroll
mobile: web-only
audience: [employee]
permissions: permission-based
depth: quick
related: [my-profile-employee, payroll-data, attendance-months]
last_verified: 2026-12-10
---

# Payroll (My Profile)

## What is this page for?

This is your own payroll: the months that have been generated, the worked hours behind them,
and the net pay. It is the self-service view of Payroll Data.

## Where do I find it?

Open **My Profile** → **Payroll** in the sidebar.

On mobile, Payroll opens from the **Profile** tab and asks for your password first.

## What do I see?

A month selector and your payroll for the chosen month: **Work Minutes**, the calculated pay,
and the status. When no payroll has been generated for the month, the page says there is no
payroll data.

Only your own rows are shown.

## Buttons and destinations

| Control | Exact label | What it does | Destination |
|---|---|---|---|
| Change month | month selector | Shows another month | Updates the page in place |
| Unlock | password prompt (mobile) | Opens payroll after a password check | Shows the payroll |
| Back | **Back** | Returns to the previous page | Opens the previous screen |

## Rules and consequences

- Payroll rows are created by **Generate** on Payroll Data, not by the employee.
- The amount follows the company payroll configuration; the employee cannot change it.
- On mobile, payroll stays unlocked for a short time and requires the password again after
  that, or after leaving the Profile tab.
- Payroll amounts are sensitive personal data. This page shows only your own rows.
- A month with no generated row shows no pay.
- Times and money use the company clock and currency.

## If something goes wrong

**The month shows no payroll.**
Payroll has not been generated for that month yet. Ask your manager.

**The amount looks wrong.**
Compare the **Work Minutes** with your attendance month. If attendance was not collected before
generation, payroll used older totals.

**The password prompt does not accept the password.**
Use the same password you sign in with. After several failures, ask the company owner to reset
it.

**“Failed to load payroll.”**
The page did not load. Reload it.

## Why can't I see it?

Some companies hide the My Profile group. On mobile, payroll is inside Profile. If neither is
available, your role does not include payroll; ask the company owner.

## Mobile

The mobile path is **Profile** → **Payroll**, protected by the password gate. Leaving Profile
clears the unlock so payroll cannot reappear without a fresh password.

## Related pages

- [Payroll Data](../payroll/payroll-data.md) — where payroll is generated.
- [Attendance (My Profile)](attendance.md) — the hours behind the pay.
- [Employee (My Profile)](employee.md) — your own record.

## Not available yet

- Downloading a payslip.
- Editing a payroll row.
- Viewing another employee's payroll.
