---
id: faq-getting-started
title: Getting started & company setup
kind: faq
source: In-app FAQ page
questions: 8
last_verified: '2026-12-09'
---

# Getting started & company setup

## What is Skyceer, and what can one company workspace manage?

Skyceer is a multi-tenant business management platform. One company workspace holds selling, stock, people, operations, money, and settings, while branches and warehouses are locations inside that company. Every record belongs to exactly one company, so another company never sees your products, customers, orders, or employees. The same platform serves retail, hospitality, clinics, schools, and offices; what changes is your categories, custom fields, locations, and permissions — not the core screens.

> **Note:** A company is the data boundary. Branches and warehouses are locations inside it, not separate tenants.

## How do I create an account and set up my company?

Create your user account from the sign-up page with an email address and password. The account is the login, not the company: once you are signed in, create the company if your account is allowed to do so, or open the company you were added to. When the company is created, Skyceer creates the owner employee, roles, categories, policies, operations, and a promotional credit balance so the workspace is usable immediately.

1. Sign up with your email address and a password.
2. Create the company and enter its name, country, currency, and timezone.
3. Open Settings → Company to add the logo and contact details.
4. Add your first branch, then create employees. The owner can also give an employee a login and send a password setup link.

## What does Skyceer create automatically when a company is created?

A new company starts with the records it needs to be usable: an Owner employee and Owner role, the standard roles and policies, categories with their dynamic property mappings and table layouts, the five operations, payment methods for the company's country, and a company wallet with a promotional credit balance. Each branch or warehouse you add receives its own operation appointments, and each branch receives payment-method appointments. You do not need to build these by hand before your first sale.

> **Note:** Automatic records are a starting point, not a finished configuration. Review roles, categories, and payment methods before staff sign in.

**Where to go**

- Open **Operations** → **Operations**.
- Open **Authorization** → **Roles**.

## What is the difference between a User and an Employee?

A User is a login identity: an email address, password, session, and access to one or more companies. An Employee is a company record: the person's name, role, branch, category, shifts, attendance, payroll, and permissions inside that company. A User can be linked to an Employee, but an Employee can exist without a login — useful for staff who never sign in. Only the company owner can create a login for an employee. The employee sets their own password from a 15-minute email link; nobody, including the owner, sees the generated password. A login belongs to one owner and cannot be shared across owners. If the same person works for two companies owned by the same owner, they can have one User and one Employee record in each company.

> **Note:** Removing a login does not delete the employee's history. Removing an employee is a company record change and affects their shifts, attendance, and payroll access.

## What is the Owner role, and can ownership be transferred?

The Owner role is the company's protected top-level role. The owner bypasses permission checks, cannot be renamed or deleted through the UI, and is the only role that can manage certain company settings. Ownership transfer is not available yet: there is no screen to move the Owner role to another employee, and the owner record is created with the company. Until that changes, contact Skyceer support if the owner must change; this answer will be updated when transfer ships.

## What is the difference between a branch and a warehouse?

A branch is a selling or service location: the shop, restaurant, clinic, hotel front desk, or office where customers are served. It owns employees, orders, payment methods, facilities, and branch-scoped operations such as POS and Booking. A warehouse is a stock-holding location: it owns stock rows and every import, export, transfer, adjustment, and cycle count. A branch can have one or more warehouses, and stock always belongs to a warehouse — never directly to a branch. This is why a branch can sell a product while the quantity lives in a warehouse ledger.

## What is the recommended setup order for a new company?

Use this order to avoid rework. Every step can be changed later, but doing the structure first means you do not have to re-enter products, stock, or employees after the layout changes.

1. Company details: name, country, currency, timezone, logo, and contact information.
2. Locations: create branches first, then the warehouses that hold their stock.
3. People: departments and employee groups, then employees and their roles.
4. Permissions: review roles and policies before staff sign in.
5. Catalog: categories and dynamic fields, then products, services, and suppliers.
6. Stock: open stock rows and receive the opening quantities.
7. Money: tax configuration, payment methods, and discounts.
8. Operations: activate the consoles each location needs and choose their roles.
9. Test: sell one product, take one payment, and print one receipt.

## How do roles, policies, and permissions decide what I can see?

A role is a named bundle of policies assigned to an employee. A policy grants one action on one resource — for example, 'read Products' or 'update Orders' — and may carry tag conditions that narrow it to records with a specific tag. Permissions are the effective rights produced by the employee's roles; every company request is checked against them, and the Owner bypasses the check. Inactive policy appointments do not grant access, and permission changes are recorded in Permission Logs. If a page is missing for someone, start by checking their role and the policy's active state, not by creating a new role.

**Where to go**

- Open **Authorization** → **Permissions**.
- Open **Authorization** → **Permission Logs**.
