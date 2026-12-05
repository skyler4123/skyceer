---
id: sales-discount-groups
title: Discounts
kind: sidebar
group: Sales
sidebar_item: Discounts
mobile: web-only
audience: [employee]
permissions: permission-based
depth: quick
related: [sales-orders, sales-customers, catalog-products]
last_verified: 2026-12-05
---

# Discounts

## What is this page for?

A discount campaign (a discount group) holds a set of discount codes that customers can
redeem. The campaign defines the amount, the budget, the validity window, and the status;
the codes are generated in batches and tracked one by one.

## Where do I find it?

Open **Sales** → **Discounts** in the sidebar.

The page is web-only. It is available to anyone whose role includes reading discount
groups; creating and editing need the matching create and update permissions.

## What do I see?

A table with **Name**, **Prefix**, **Type**, **Budget**, **Status**, **Validity**, and
**Codes**.

- The campaign name links to its detail page.
- Page controls at the bottom move between pages.

The campaign detail page shows the campaign name, **Budget**, a status action
(**Activate** or **Pause** depending on the current status), and a **Codes** section with
a status filter (**All**, **Unused**, **Pending**, **Used**, **Expired**), a search, and
**Export CSV**.

The codes table shows **Code**, **Status**, **Amount**, **Used At**, and **Customer**, with
a **Copy Code** action per row.

## Buttons and destinations

| Control | Exact label | What it does | Destination |
|---|---|---|---|
| New campaign | **New Campaign** | Opens the form for a new campaign | Opens a separate form page |
| Row name | the campaign name | Opens the campaign detail page | Opens the campaign detail page |
| Save new campaign | **Save Campaign** | Creates the campaign | Returns with a success message |
| Save changes | **Save Changes** | Saves the campaign settings | Returns with a success message |
| Activate | **Activate** | Turns the campaign on | Posts the action and refreshes |
| Pause | **Pause** | Turns the campaign off | Posts the action and refreshes |
| Generate more codes | **Generate More Codes** | Opens the generator for this campaign | Opens the new campaign page in generation mode |
| Copy code | **Copy Code** | Copies the code to the clipboard | No page change; shows “Copied” |
| Export | **Export CSV** | Downloads the filtered codes | Downloads a CSV file |
| Filter codes | status filter | Shows All, Unused, Pending, Used, or Expired codes | Reloads the codes table |

## Rules and consequences

- A campaign name is required.
- A campaign is either a **percentage** discount (with an optional maximum amount) or a
  **fixed amount** discount. Fill the matching field.
- **Total Budget** caps the money the campaign can give away across all codes.
- **Prefix** starts each generated code, so codes are recognisable by campaign.
- **Start** and **End** define validity. Codes outside the window show as Expired.
- The campaign status controls whether codes can be redeemed. Use **Activate** and
  **Pause** on the detail page.
- Code statuses are **Unused**, **Pending**, **Used**, and **Expired**. Pending means a
  redemption is in progress.
- Every code is single use; the table shows who used it and when.
- A campaign cannot be deleted from this page.

## If something goes wrong

**“Campaign not found.”**
The campaign was removed, or the link is stale. Go back to **Sales** → **Discounts**.

**“Failed to update campaign.”**
The status change did not save. Reload the page and try again.

**A code is rejected at checkout.**
Check the campaign status (it must be active), the start and end dates, and the code
status. A used, expired, or paused code is refused.

**No codes were generated.**
Open **Generate More Codes** from the campaign page and create a batch.

**“Failed to load discount campaigns.”**
The list did not load. Reload the page. If it keeps failing, open **System** → **Help
Center**.

## Why can't I see it?

The page needs permission to read discount groups. If the item is missing from your
sidebar, your role does not include it. Generating codes needs update permission. Ask the
company owner to check your role on the Permissions page.

## Mobile

Discounts is not part of the mobile app. Codes are redeemed in the POS, which is available
on mobile.

## Related pages

- [Orders](orders.md) — where a discount can be applied.
- [Customers](customers.md) — who redeems the codes.
- [Products](../catalog/products.md) — what the discount applies to.

## Not available yet

- Deleting a campaign from the page.
- Editing an individual code.
- Restricting a campaign to specific products, categories, or customers.
- Scheduling a campaign to start automatically in the future.
