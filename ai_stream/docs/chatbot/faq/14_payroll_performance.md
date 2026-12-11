---
id: faq-payroll-performance
title: Payroll & performance
kind: faq
source: In-app FAQ page
questions: 9
last_verified: '2026-12-11'
---

# Payroll & performance

## Is Skyceer a payroll calculator or a payroll record?

The intended design is a payroll record: Skyceer exposes attendance and salary inputs, stores the finished figures, and lets you review, approve, and pay them. Today a draft generator also derives amounts from salary, allowance, overtime, and configured rates, which is a temporary convenience rather than a full payroll engine. Skyceer does not file taxes or maintain jurisdiction-specific payroll law. The documented direction is client-calculated results stored back into Skyceer.

## How do I generate a payroll month?

Open Payroll Data, choose the month, and select Generate. Skyceer reads the month's attendance summaries, the employees selected in Payroll Config, and each employee's salary and allowance, then creates or updates one draft payroll per employee and month. Existing rows are updated rather than duplicated. Review the drafts before changing their status; a month with no attendance summary produces no rows.

**Where to go**

- Open **Payroll** → **Payroll Data**.

## What do draft, approved, and paid mean?

Draft is the working state: the figures can still change and the row is not committed. Approved means a reviewer accepted the figures for payment, and paid means the money was disbursed and the row is history. The status change is explicit; generating again does not silently mark a month approved or paid. Approved and paid rows should be treated as frozen, which is why the current editor only permits status and notes.

## Can I edit payroll amounts?

Not from the web editor today. The payroll row exposes status and notes; the money fields are produced by the generator and the editor does not accept them. That is a gap for teams that calculate payroll outside Skyceer and need to post the finished figures back. The intake path for client-calculated amounts, draft-only editing, and an audit trail is tracked in the Payroll backlog section.

## Who can see payroll, and why does mobile ask for a password?

Payroll access follows the normal payroll permission: the employee can see their own record through My Profile → Payroll, and managers or administrators need the payroll policy for the company-wide list. Mobile adds a password gate before showing the employee's own payroll, and the unlock lasts five minutes per company. The gate protects salary figures on a shared or unlocked phone; it does not replace the server-side permission check.

## What does KPI measure today?

KPI v1 measures paid orders per employee: how many paid orders an employee is credited with, and the revenue those orders represent. It is a visibility tool, not a bonus engine. Scores are computed on demand for a date range, so changing a rule changes the next view without rewriting history. Tasks, projects, attendance, and manual metrics are not part of v1; they would be added as new metric classes.

## How is an order credited to an employee, and what happens to unattributed orders?

The order stores one credited employee, which is not always the creator. POS sets the signed-in employee, and the web order form exposes an employee picker that defaults to the signed-in person. Historical orders with no employee stay unattributed: they are shown in a separate leaderboard line and excluded from employee scores, so a low score caused by missing attribution is visible instead of hidden. One order cannot be split across employees.

## How do KPI targets, weights, and periods work?

Each KPI rule has a metric, a direction (higher or lower is better), a period, an optional target, a weight, and optional category/branch/department/role scope. Achievement is actual divided by target, or target divided by actual for lower-is-better metrics, uncapped and rounded to one decimal; a rule without a target is shown but excluded from the composite. The composite is the weighted average of the scored rules. Periods include this month, last month, this quarter, last quarter, this year, and a custom range.

**Where to go**

- Open **Organization** → **Performance**.

## Does KPI affect pay or bonuses?

No. KPI is a visibility tool: it scores paid orders per employee for a selected period, with no result snapshots, bonus calculation, commission, or payroll link. A manager can use the scorecard in a review, but changing a payroll row is a separate action and is not automatic. Compensation automation and commission are tracked in the ERP backlog, not in KPI v1.
