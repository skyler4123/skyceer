---
id: exams
title: Exams
kind: sidebar
group: Exams
sidebar_item: Exams
mobile: web-only
audience: [employee]
permissions: permission-based
depth: quick
related: [exams-questions, exams-my-exams, organization-employees]
last_verified: 2026-12-05
---

# Exams

## What is this page for?

An exam is a set of questions assigned to employees with a duration and a pass mark. This page
creates exams, publishes them, archives them, and shows the results summary.

## Where do I find it?

Open **Exams** → **Exams** in the sidebar.

The page is web-only. It is available to anyone whose role includes reading exams; creating and
editing need the matching permissions.

## What do I see?

A list with a status filter (**All Statuses**) and **Add Exam**.

Each exam shows its **Status**, **Duration**, **Assigned** employees, **Attempts**, and
**Average Score**. The **Exam Summary** shows the per-employee result.

Actions include **Edit**, **Archive**, and **Delete**.

## Buttons and destinations

| Control | Exact label | What it does | Destination |
|---|---|---|---|
| Add | **Add Exam** | Opens the form for a new exam | Opens a separate form page |
| Edit | **Edit** | Opens the exam form | Opens a separate edit page |
| Publish | publish action | Makes the exam available to assignees | Posts the action and refreshes |
| Archive | **Archive** | Asks “Archive this exam?” and hides it from employees | Posts the action and refreshes |
| Delete | **Delete** | Asks “Delete this exam?” and removes it | Returns to the list |
| Summary | **Exam Summary** | Shows results per employee | Opens the summary |
| Back | **Back** | Returns to the list | Opens the Exams list |

Archiving and deleting both warn that employees will no longer be able to start the exam.

## Rules and consequences

- An exam needs questions from the question bank, a duration, and a pass mark.
- Only published exams can be started by employees.
- Archiving keeps the results; employees can no longer start a new attempt.
- Deleting removes the exam; results already recorded are affected by the deletion.
- Attempts are timed by the duration. A submitted attempt is graded automatically.
- Results feed the summary and the employee's **My Exams**.

## If something goes wrong

**Employees cannot see an exam.**
Check its status. A draft or archived exam is not offered.

**An employee cannot start it.**
They may have used their allowed attempts, or the exam was archived after assignment.

**Scores look wrong.**
Open **Exam Summary** and check the attempt. Automatic grading uses the correct answers in the
question bank.

**“Exam not found.”**
The exam was deleted, or the link is stale. Go back to the list.

**“Failed to load exams.”**
The list did not load. Reload the page.

## Why can't I see it?

The page needs permission to read exams. If the item is missing from your sidebar, your role
does not include it. Ask the company owner to check your role on the Permissions page.

## Mobile

Exams is not part of the mobile app. Employees take exams on the web.

## Related pages

- [Question Bank](questions.md) — where exam questions are created.
- [My Exams](my-exams.md) — the employee's view of assigned exams.
- [Employees](../organization/employees.md) — who is assigned.

## Not available yet

- Randomising questions per attempt.
- A time-limited assignment window.
- Taking exams on mobile.
