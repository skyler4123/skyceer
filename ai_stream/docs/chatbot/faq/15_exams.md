---
id: faq-exams
title: Exams
kind: faq
source: In-app FAQ page
questions: 9
last_verified: '2026-12-11'
---

# Exams

## What is the Question Bank vs an Exam?

The Question Bank is the reusable pool: each question has a type, points, optional choices, and a category such as Safety or Customer Service. An Exam is a scored definition built from selected questions, with a duration, pass mark, attempt limit, and shuffle setting. You can reuse one question in several exams, and editing the bank is separate from publishing an exam. Exams and questions are company-scoped and web-only.

## Which question types are supported?

Three types: single choice, true/false, and text. Single choice needs at least two options and exactly one correct option; true/false has exactly two options with one correct; text has no options and may have a model answer used for manual grading. Multi-select is not exposed in the UI even though the schema can store selected options. Points are set per question and snapshotted when an attempt starts.

## How do I build, publish, and assign an exam?

Create the exam, set its duration, pass mark, attempt limit, and shuffle option, then add questions from the bank in the order you want. Save it as a draft while you work. Publish when the question set is complete; only a published exam can be assigned. Assignment creates an employee exam row for each selected employee, and the employee starts it from My Exams.

**Where to go**

- Open **Exams** → **Exams**.
- Open **Exams** → **Question Bank**.

## Why can’t I publish or assign an exam?

An exam cannot be published until it has at least one question; the publish action fails rather than creating an empty assessment. Assignment requires the exam to be published, and an archived exam cannot be assigned or started, though attempts already in progress may finish. If the exam looks published but assignment is unavailable, check its status and whether the employee already has an active attempt.

## How do attempts, deadlines, and retakes work?

An employee has at most one active attempt per exam. Starting uses the assigned row or creates the next attempt when attempts remain; a null attempt limit means unlimited. The server stores the deadline, the timed page keeps it across refreshes, and a 30-second grace period absorbs network latency before an overdue attempt is expired. Retakes are employee-initiated from My Exams after a graded or expired attempt, if attempts remain; a manager can raise the limit.

## How is an exam scored, and who grades text answers?

Objective answers earn full points or zero; text answers are graded manually from zero to the question's points, and a text answer counts as correct only at full points. The score is earned points divided by total points, multiplied by 100, and the exam is passed when the score reaches the pass mark. The points possible are snapshotted when the attempt starts, so later edits to the bank do not change a running or graded attempt.

## What does the exam summary count?

The summary is per employee, not per attempt: an employee who failed then passed counts once as passed and zero as failed, and the best graded score feeds the average. It also shows pending review, expired attempts, and per-question statistics from graded answers only. Skyceer keeps one summary per exam, refreshed by a background process after assignment, start, submit, grade, or expiry, and by the manual Refresh Summary action.

## Do question edits change past attempts?

No. At attempt start, Skyceer snapshots each question and its options into the answer row and stores the displayed option order. Later edits to the question bank never rewrite a running or completed attempt, which is why a result can look different from the current question text. Choice order may be shuffled per attempt for single choice; true/false is never shuffled.

## Are exams available on mobile?

Not yet. Exams, the Question Bank, My Exams, and the timed attempt page are web-only; the Android shell has no exam tab or route. Employees must use the web app to take an assessment. Mobile exam pages are tracked as a follow-up, and no notification is sent when an exam is assigned.
