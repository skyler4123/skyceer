---
id: faq-customization-payment-methods
title: Customization & payment methods
kind: faq
source: In-app FAQ page
questions: 10
last_verified: '2026-12-11'
---

# Customization & payment methods

## How do categories, dynamic properties, and dynamic tables work together?

One category owns three related pieces: the record's classification, its property mapping (what the extra fields mean), and its table configuration (which columns and filters the list shows). A record is created under a category, so its fields and list layout follow that category. The index opens on the first category for the resource unless you switch, which is why the first category should have data. These three pieces are edited on Categories, Dynamic Properties, and Dynamic Tables, not on the record form.

**Where to go**

- Open **Platform** → **Categories**.
- Open **Platform** → **Dynamic Properties**.
- Open **Platform** → **Dynamic Tables**.

## What field types can I add, and how many?

You can map five types: text, whole number, decimal (up to four decimal places), yes/no, and date and time. Skyceer assigns the field automatically; you choose the label and type, not a column name. The available fields per type are finite and shared by the resource, so a category can only use the fields that exist. Blank values are allowed, and the type rule is enforced on save; custom validation rules are not supported.

## How do I store sensitive personal data in a custom field safely?

Open Dynamic Properties, open the field's Configure panel, and label it under Personal data: choose Sensitive personal data for bank details, health information, identity numbers, or salary, and add a short Purpose such as Payroll payout. Choose Personal data (basic) for contact details and Not personal data for fields like shoe size. Save with Save Changes. Fields you leave unlabelled on employee and customer records are treated as sensitive automatically, so they stay hidden and masked until you label them.

**Where to go**

- Open **Platform** → **Dynamic Properties**.

## Who can see sensitive field values?

Sensitive fields start hidden in dynamic tables. In employee and customer lists and details, their values show as dots for most people; the company owner, Skyceer staff, and the person the record belongs to see the real values. People who can edit the record see the real values in the edit form, so only give edit access to people who should see them.

## Can I search, filter, or export sensitive field values?

Search and filters on employee and customer records do not search category-field values, so you cannot find a record by a bank account number; search by name, code, or the standard columns instead. Exports skip hidden columns, and sensitive values are masked for everyone except the company owner, Skyceer staff, and the person themselves. Skyceer hides and masks sensitive fields by default to protect your employees' and customers' private data from anyone who merely has page access.

## How do I hide, reorder, or filter columns?

Open Dynamic Tables, choose the category, and edit its table configuration. Each column can be visible or hidden, has an order, and can opt into search or a filter; a filter can be a range or a set of buckets for numbers and dates. The record form still shows the fields for that category, so hiding a column only changes the list, not the stored value. The first column is typically the record name and should stay visible.

## What are table config logs for?

Table Config Logs record changes to a table configuration: who changed it, when, and what changed. Use them when a column disappears, a filter behaves differently, or two administrators disagree about the layout. The log is an audit trail, not an undo button; to restore a layout, edit the table configuration back to the intended columns. Similar logs exist for attendance, event, and workflow configuration changes.

**Where to go**

- Open **Platform** → **Table Config Logs**.

## How do company-level and branch-level payment methods differ?

The payment method catalog is global, but a link connects a method to your company or one branch. Company-level links are the defaults and the only ones listed on the Payments dashboard. Branch links are copied from active company methods when the branch is created and can hold their own merchant account details, so different branches can collect into different bank accounts. A branch method stays inactive until the company-level method is active.

**Where to go**

- Open **Platform** → **Payment Methods**.

## Why can’t I activate a branch payment method, and do branch methods follow later company changes?

A branch method can only be active while the same method is active at the company level; the toggle is disabled with an “enable at company level first” hint. Disabling a method at company level cascades the lifecycle status to every branch. Other changes do not cascade: branch links are copied when the branch is created, so a method activated later for the company does not automatically appear on existing branches; create it for those branches explicitly.

## How do I customize the sidebar with quick links?

Open Settings → Quick Links. The editor lets the owner create Quick Links groups and items with a name and a URL; Quick Links groups render between Operations and My Profile in the built-in sidebar for the whole company. Use an in-app path such as a filtered order list or a dashboard, not an external script. Saving refreshes the browser data and reloads the sidebar; only the owner can update this configuration.

**Where to go**

- Open **Settings** → **Quick Links**.
