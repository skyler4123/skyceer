---
id: faq-dashboard-analytics
title: Dashboard & Analytics
kind: faq
source: In-app FAQ page
questions: 7
last_verified: '2026-12-05'
---

# Dashboard & Analytics

## What is the difference between Dashboard and Analytics?

Dashboard is the morning briefing: what needs attention right now, with a fixed view of this month and the last 30 days. Analytics is the periodic review: choose a period and compare revenue, margin, customers, stock, and workforce with the period before. Dashboard links to Analytics for financial readers; Analytics does not replace the live operational numbers on the Dashboard.

## What does Dashboard show, and how do I hide blocks?

Dashboard has up to ten blocks: company details, key metrics, revenue and orders, sales channels, needs attention, recent orders, top customers, staff today, upcoming events, and the company wallet. Open Config, uncheck the blocks you do not need, and save; hidden blocks keep their settings and can be restored later. The block order is fixed, and financial blocks are hidden automatically from employees who cannot read invoices.

**Where to go**

- Open **Settings** → **Dashboard Config**.

## Why is Dashboard fixed to “this month”?

The Dashboard is designed as a short morning briefing, so it always shows the current calendar month and a 30-day trend. Use Analytics when you need last month, the last six months, this year, or a comparison with the previous period. The month boundary follows the application time zone, so a company far from UTC can see the first or last day shift at the edge of a month.

## Why do some employees not see financial blocks?

Revenue, margin, top customers, trend charts, and the wallet require permission to read invoices. Employees without that permission still see the operational blocks: attention items, recent orders, staff, and upcoming events. Block visibility is company-wide, while the financial gate is per employee, so two people can open the same Dashboard and see different money blocks. Grant the invoice read policy if a role needs the financial view.

## How is revenue calculated, and why can gross margin be blank?

Revenue is the total of paid invoices in the selected period, calculated by the same shared revenue calculator used by Analytics and KPI. Gross margin subtracts tracked cost from that revenue, so it is only meaningful when product costs are filled in. The cost-coverage figure beside it shows how much of the revenue has a known cost; when coverage is low, the margin is blank rather than a misleading zero. Fill product costs to improve both numbers.

## What periods, comparisons, and metrics does Analytics use?

Analytics offers this month, last month, the last six months, and this year. Every number is compared with the immediately previous period, not with the same period last year. The page covers key pillars, secondary metrics, revenue versus tracked cost, revenue mix by category and branch, top products and services, customer cohorts, inventory velocity, workforce hours, and top customers by lifetime value. Cohort retention is capped at six months, and there is no export, drill-down, or forecast yet.

## Why don’t numbers update immediately?

Dashboard data is cached for about five minutes, so a sale or stock change can take a few minutes to appear there. Operational consoles are different: Store Manager refreshes every 60 seconds, Reception every 20 seconds, and both have a manual refresh. Analytics is calculated when you open or change the period, so it reflects the moment of the request. If a number still looks wrong after a refresh, check the source page (orders, invoices, or stock) before treating it as a reporting bug.
