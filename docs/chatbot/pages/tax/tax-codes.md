---
id: tax-codes
title: Tax Codes
kind: sidebar
group: Tax
sidebar_item: Tax Codes
mobile: web-only
audience: [owner]
permissions: owner-only
depth: quick
related: [tax-config, tax-data, catalog-products, catalog-services]
last_verified: 2026-12-05
---

# Tax Codes

## What is this page for?

Tax codes are the rates the company charges on products and services. Each code has a
name, a rate, and a price treatment, and can be chosen on a product or service or set as
the company default.

Use it to define the rates once, then let products, services, and the default point at
them.

## Where do I find it?

Open **Tax** → **Tax Codes** in the sidebar.

The page is web-only and **owner-only**. No role grant opens it; only the company owner
can add, edit, or discard a tax code.

## What do I see?

A table with **Name**, **Code**, **Rate**, **Price treatment**, **Used by**, and
**Actions**.

- **Rate** is shown as a percentage.
- **Price treatment** says whether the price includes the tax or the tax is added on
  top.
- **Used by** counts the products and services that currently use the code, such as
  “3 Products · 1 Services”.
- **Actions** holds the edit pencil and a trash icon whose tooltip reads **Discard tax
  code**.
- When a code has a description, it appears under its name.
- When there are no codes, the page shows “No tax codes yet” with a short explanation
  and an **Add tax code** button.

The add and edit forms open in a dialog over the list. They contain **Name**, **Code**,
**Tax type**, **Tax rate (%)**, **Price treatment**, and **Description**, plus a short
reference box titled **How the rate applies**.

## Buttons and destinations

| Control | Exact label | What it does | Destination |
|---|---|---|---|
| Add | **Add tax code** | Opens the form for a new rate | Opens a dialog; no page change |
| Edit | pencil icon | Opens the form with the code's values | Opens a dialog; no page change |
| Save | **Save tax code** | Saves the new or edited code | Closes the dialog and refreshes the list with a message |
| Cancel | **Cancel** | Leaves the form without saving | Closes the dialog |
| Discard | trash icon (tooltip **Discard tax code**) | Asks for confirmation, then removes the code from use | Closes the confirmation and refreshes the list |

Discarding asks “Discard tax code?” and warns that products and services using it fall
back to the company default, while past sales keep their snapshot.

## Rules and consequences

- Only the owner can open this page or change a code.
- A name is required and can be at most 255 characters.
- The code is optional. Leave it blank and one is generated from the name — uppercase,
  with underscores for spaces, for example `VAT_10`. A typed code is upper-cased and can
  be at most 32 characters.
- Codes must be unique inside the company.
- The tax rate is required and must be between 0 and 100, with up to two decimals.
- The tax type is VAT, GST, or Sales tax.
- **Price treatment** changes checkout maths:
  - **Add this tax on top of the price** — a 100,000 price becomes 110,000 at 10%.
  - **Prices include this tax** — a 110,000 price contains 10,000 tax and 100,000 net.
- The company default is not set here. It is set in **Tax** → **Tax Config** and applies
  to products and services that have no code of their own.
- Discarding a code does not rewrite past sales. They keep the rate they were sold with.
- Products and services that used a discarded code fall back to the default.

## If something goes wrong

**“Tax rate must be a number between 0 and 100.”**
The rate is missing or out of range. Enter a number such as `10` or `8.5`.

**“Name can't be blank.”**
Give the code a name before saving.

**“Code has already been taken.”**
Another code in the company uses that code. Type a different one or leave the field
blank to generate one.

**“Failed to save tax code.”**
The dialog stayed open because the save failed. Check the fields and try again. If it
keeps failing, open **System** → **Help Center**.

**“Failed to load tax codes.”**
The list did not load. Reload the page.

**“Failed to discard tax code.”**
The code was not removed. Reload and try again.

**A product or service shows “Company default”.**
Its own tax code is empty, so it uses the default from Tax Config. Set a code on the
product or service if it needs a different rate.

## Why can't I see it?

Tax Codes is owner-only. If you are signed in as anything other than the company owner,
the item is not in your sidebar and the page is not available. Ask the owner to add or
change the rate.

## Mobile

Tax Codes is not part of the mobile app. Open the product in a desktop browser.

## Related pages

- [Tax Config](tax-config.md) — the default rate and the sources Tax Data reads.
- [Tax Data](tax-data.md) — where collected tax is reviewed.
- [Products](../catalog/products.md) — the items that can carry a tax code.
- [Services](../catalog/services.md) — the services that can carry a tax code.

## Not available yet

- Choosing the company default here; Tax Config owns it.
- The withholding tax type. The form offers VAT, GST, and Sales tax.
- Restoring a discarded code.
- Reassigning many products or services to another code at once.
