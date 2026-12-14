# Page Help Panels

> **Status:** Live on all 69 company web index pages. Signed-in, web-only, client-side only.
> **Coverage:** every company index page — title-adjacent, shared table title, Calendar toolbar, or a title row added for a previously title-less page (see §6).
> **Rule of thumb:** the panel is a signpost (what/why/how + links), not an article. Long explanations belong in the FAQ.

## 1. What it is, and why

Skyceer has many company pages. A new employee can recognise the page they need (Employees) but not the supporting pages around it (Roles, Permissions), and nothing on a page says what it owns or where to go next.

The Page Help panel puts a small `info` icon after a page title. Clicking it opens one short card:

1. **What the page is** — one purpose sentence.
2. **How it works** — up to three short rules or consequences the user would otherwise learn by breaking something.
3. **Related** — two to three links to the pages users usually need next.

It replaces in-body explainer banners, which consume vertical space and cannot always be shortened enough to fit.

## 2. Files

| File | Responsibility |
|---|---|
| `app/javascript/controllers/page_help/content.js` | Single source of truth: one entry per page, English only (every string is a `translate()` key) |
| `app/javascript/controllers/helpers/page_help_helpers.js` | `pageHelp(key)` renders the trigger + `<template>` panel; all copy resolves through `translate()` |
| `app/javascript/controllers/popover_controller.js` | Shared click popover: template source, outside click, `Esc`, focus, viewport clamping |
| `app/javascript/controllers/helpers/dictionary.js` | Shared chrome strings + the Page Help Vietnamese section (`// === Page Help ===`) |
| `spec/features/companies/page_help_spec.rb` | Content contract: one generated scenario per covered page (icon, purpose, bullets, links) |
| `docs/FAQ.md` | Owns the detailed product answers the panel links to |

No backend, route, model, or policy changes are involved. Links reuse existing `Helpers.*_path(companyId)` functions.

## 3. Anatomy and behavior

```
Support Tickets (i) [3 Open]                     [+ New Ticket]
                └─ click → card below the icon:
                   purpose sentence
                   HOW IT WORKS  • • •
                   RELATED       ↗ New Ticket  ↗ Browse FAQ  ↗ Notifications
```

- **Trigger:** `button[data-popover-trigger]` with `data-page-help="<key>"`, `aria-label="About this page"`, `aria-haspopup="dialog"`, `aria-expanded` synced by the controller.
- **Open:** click. The panel is appended to `<body>` by the popover controller, so it is never clipped by card or table overflow.
- **Close:** click outside, click the trigger again, or `Esc`. Focus returns to the trigger.
- **Keyboard:** opening moves focus into the panel, so `Tab` walks the links.
- **Viewport:** panel is `w-[360px] max-w-[calc(100vw-32px)]` and the controller clamps it to the viewport on both axes.
- **Missing key:** `pageHelp("unknown")` logs `[pageHelp] no help entry for "unknown"` and returns `""`; the page still renders its title.

## 4. Content rules (hard budget)

| Part | Budget | What belongs there |
|---|---|---|
| Purpose | ≤ 20 words, one sentence | What the page is for, in the user's words |
| How it works | ≤ 3 bullets, ≤ 12 words each | Rules, consequences, defaults, visibility — things that surprise people |
| Related | 2–3 links | The pages users need *next*, not every page in the group |

- **Do not duplicate the FAQ.** If the answer needs detail, steps, numbers, or examples, it belongs in `docs/FAQ.md`; the panel links to it.
- **Respect the audience.** Two to three links only, and never link an everyone-page to an owner-only page. On `my_exams`, link to Notifications / My Profile / Help Center, not Exams. On owner surfaces (roles, permissions, policies) sibling links are fine.
- **One owner per concept.** A label, rule, or default has one home. If the panel and a page/FAQ disagree, the page/FAQ wins and the panel is the bug.
- Write for a first-week user: no internal terms, no storage keys, no raw status codes.
- No raw JSON, IDs, or property slot names (see `AGENTS.md` UI rules).

## 5. Content model

`app/javascript/controllers/page_help/content.js` (English only):

```js
export const PAGE_HELP = {
  company_tickets: {
    purpose: "Ask Skyceer support for help and track every request until it is resolved.",
    how: [
      "New tickets start as Only me; switch to Everyone to share them."
    ],
    links: [
      {
        label: "New Ticket",
        icon: "add",
        path: (companyId) => Helpers.new_company_company_ticket_path(companyId)
      }
    ]
  }
}
```

- Every string here is a `translate()` key. Vietnamese lives in `app/javascript/controllers/helpers/dictionary.js` under `// === Page Help ===`; never define `{ en, vi }` or a `vi` value in the content file.
- `icon` is a Material Symbols name (`add`, `menu_book`, `notifications`, …).
- `path` receives the current company id and returns a plain href. Reuse `Helpers.*_path`; never hardcode a URL.
- Add the Vietnamese to `helpers/dictionary.js` in the same change. A missing `vi` is a bug, not a fallback plan.

## 6. Insertion modes

Pick the mode by how the page renders its title.

### 6.1 Title-adjacent (default)

Call the helper right after the title, inside the existing title row. Keep the existing heading level (`h1`/`h2`) and classes.

```js
<div class="flex items-center gap-2">
  <h2 class="text-xl font-bold text-foreground">${translate("Roles")}</h2>
  ${pageHelp("roles")}
</div>
```

- In a `justify-between` row, wrap only the title + icon; leave the action on the right.
- If the title carries `mb-6`, move the margin to the wrapper.
- Remove an in-body sentence only when it **only** restates the purpose.

### 6.2 Shared table title (27 pages)

Those index pages render their title through `renderTableTitle()` in `companies/layout_controller.js`. The helper belongs there, keyed by the URL resource segment, so one edit covers every page:

```js
const helpKey = parts.length === 3 && parts[0] === 'companies' ? parts[2] : null

return `
  <div class="flex items-center justify-between mb-4">
    <div class="flex min-w-0 flex-1 items-center gap-2">
      <h2 class="truncate text-lg font-bold text-foreground">${resourceName} - ${category.name}</h2>
      ${helpKey ? pageHelp(helpKey) : ''}
    </div>
    ...
  </div>`
```

`renderTableTitle()` returns `''` when there is no category, so the icon appears only when the title does. `event_configs` never resolves a category, so it uses §6.4 instead.

### 6.3 Toolbar (Calendar)

The Calendar `<h1>` is the anchor date ("December 2026"), not a page title. Put the trigger at the end of the view switcher:

```js
<div class="flex gap-2 flex-wrap">
  ...Month / Week / Day buttons...
  ${pageHelp("calendars")}
</div>
```

### 6.4 Title-less pages

Add a compact title row as the first child of the page card, using the sidebar label (the page finally names itself):

```js
<div class="mb-4 flex items-center gap-2">
  <h2 class="text-xl font-bold text-foreground">${translate("Categories")}</h2>
  ${pageHelp("categories")}
</div>
```

### 6.5 Always

1. Pick the key: the sidebar key when the page has one (`roles`, `permissions`, `employees`, `property_mappings`, …), otherwise the URL resource segment.
2. Add the entry to `PAGE_HELP` following the budget in §4.
3. Insert the helper with the mode above.
4. Add the page's row to the matrix spec (§8) — icon key, exact purpose, first two links.
5. Update the rollout table in §9.

## 7. Translation

- Page copy is authored in English in `content.js`; every English string is a `translate()` key.
- Vietnamese lives in `app/javascript/controllers/helpers/dictionary.js` under `// === Page Help ===` (one entry per English string). Do not put `vi` values or `{ en, vi }` objects in `content.js`.
- Shared chrome ("About this page", "How it works", "Related") and shared link labels ("New Ticket", "Browse FAQ", "Notifications") already live in the same dictionary; do not duplicate them.
- This follows `docs/LANGUAGE.md` §6: Page Help is ordinary UI copy, so the central dictionary owns its translations. The FAQ's page-scoped `{ en, vi }` corpus exception is separate.

## 8. Testing

Two layers, so the shared mechanism is not re-proven on every page.

### 8.1 Mechanism (once)

`spec/features/companies/company_tickets/index_spec.rb` proves open, purpose copy, link hrefs, outside click, `Esc` + focus return, and narrow viewport. The popover controller is shared code; do not duplicate these five interactions per page.

### 8.2 Content contract (every page)

`spec/features/companies/page_help_spec.rb` generates one scenario per row:

```ruby
"roles" => {
  path: ->(c) { company_roles_path(c) },
  purpose: "Name the job roles your company uses and control what each one can do.",
  links: {
    "Permissions" => ->(c) { company_permissions_path(c) },
    "Policies" => ->(c) { company_policies_path(c) }
  }
}
```

Each scenario visits the page, finds `button[data-page-help="<key>"]`, opens the panel, and asserts the purpose sentence, 1–3 `<li>` bullets, 2–4 links (copy uses 2–3), and the row's expected hrefs. Use the first two links of the entry so rows stay mechanically derivable.

`Esc` goes through `page.driver.browser.action.send_keys(:escape).perform` — targeting `<body>` steals focus first. No `sleep` (`docs/FLAKY_TESTS.md`).

Run: `docker compose exec web bundle exec parallel_rspec -n 12 spec/features/companies/page_help_spec.rb`

### 8.3 Vietnamese

One scenario switches the language cookie to `vi` and asserts the Help Center purpose, a bullet, a link label, and `Cách hoạt động` in the panel. That proves the central dictionary wiring; per-page copy is covered in English by the matrix.

## 9. Rollout

| Page | Key | Mode | Wave | Status |
|---|---|---|---|---|
| Help Center | `company_tickets` | title | — | Live |
| Branches | `branches` | table title | 1 | Live |
| Brands | `brands` | table title | 1 | Live |
| Customer Profiles | `customer_profiles` | table title | 1 | Live |
| Customers | `customers` | table title | 1 | Live |
| Customer Subprofiles | `customer_subprofiles` | table title | 1 | Live |
| Departments | `departments` | table title | 1 | Live |
| Documents | `documents` | table title | 1 | Live |
| Employee Groups | `employee_groups` | table title | 1 | Live |
| Employee Profiles | `employee_profiles` | table title | 1 | Live |
| Employees | `employees` | table title | 1 | Live |
| Employee Subprofiles | `employee_subprofiles` | table title | 1 | Live |
| Event Configs | `event_configs` | new title | 1 | Live |
| Events | `events` | table title | 1 | Live |
| Facilities | `facilities` | table title | 1 | Live |
| Invoices | `invoices` | table title | 1 | Live |
| Orders | `orders` | table title | 1 | Live |
| Products | `products` | table title | 1 | Live |
| Purchases | `purchases` | table title | 1 | Live |
| Refunds | `refunds` | table title | 1 | Live |
| Services | `services` | table title | 1 | Live |
| Stock Adjustments | `stock_adjustments` | table title | 1 | Live |
| Stock Exports | `stock_exports` | table title | 1 | Live |
| Stock Imports | `stock_imports` | table title | 1 | Live |
| Stocks | `stocks` | table title | 1 | Live |
| Stock Transfers | `stock_transfers` | table title | 1 | Live |
| Suppliers | `suppliers` | table title | 1 | Live |
| Tickets | `tickets` | table title | 1 | Live |
| Warehouses | `warehouses` | table title | 1 | Live |
| Analytics | `analytics` | title | 2 | Live |
| Categories | `categories` | new title | 2 | Live |
| Dashboards | `dashboards` | title | 2 | Live |
| Permissions | `permissions` | title | 2 | Live |
| Policies | `policies` | new title | 2 | Live |
| Dynamic Properties | `property_mappings` | new title | 2 | Live |
| Roles | `roles` | title | 2 | Live |
| Dynamic Tables | `table_configs` | new title | 2 | Live |
| Quick Links | `company_settings` | new title | 3 | Live |
| Discounts | `discount_groups` | title | 3 | Live |
| Imports | `imports` | title | 3 | Live |
| Notifications | `notifications` | title | 3 | Live |
| Operation Configs | `operation_configs` | title | 3 | Live |
| Operations | `operations` | title | 3 | Live |
| Payment Methods | `payment_method_appointments` | title | 3 | Live |
| Workflows | `workflows` | title | 3 | Live |
| Folders | `folders` | title | 4 | Live |
| Notification Tags | `notification_tags` | title | 4 | Live |
| Permission Logs | `permission_logs` | title | 4 | Live |
| Stock Pendings | `stock_pendings` | title | 4 | Live |
| Storage Statistics | `storage_statistics` | title | 4 | Live |
| Table Config Logs | `table_config_logs` | title | 4 | Live |
| Tax Codes | `tax_codes` | title | 4 | Live |
| Tax Data | `taxes` | new title | 4 | Live |
| Attendance Configs | `attendance_configs` | title | 5 | Live |
| Attendance Days | `attendance_days` | title | 5 | Live |
| Attendance Requests | `attendance_requests` | title | 5 | Live |
| KPI Settings | `kpi_configs` | title | 5 | Live |
| Payroll Data | `payrolls` | new title | 5 | Live |
| Performance | `performance` | title | 5 | Live |
| Shifts | `scheduled_shifts` | title | 5 | Live |
| Shift Templates | `shift_templates` | title | 5 | Live |
| Attendance Config Logs | `attendance_config_logs` | title | 6 | Live |
| Attendance Logs | `attendance_logs` | title | 6 | Live |
| Attendance Months | `attendance_months` | title | 6 | Live |
| Calendar | `calendars` | toolbar | 6 | Live |
| Event Config Logs | `event_config_logs` | title | 6 | Live |
| Exams | `exams` | new title | 6 | Live |
| My Exams | `my_exams` | title | 6 | Live |
| Question Bank | `questions` | new title | 6 | Live |

Modes: `title` = beside the page title, `table title` = shared `renderTableTitle()`, `new title` = page gained a title row, `toolbar` = Calendar view switcher.

Status: rollout complete — every company web index page is `Live` (entry + insertion + matrix row). The executed plan lives in `docs/superpowers/plans/2026-12-02-page-help-rollout.md`.

## 10. Limits / out of scope

- Company web index pages only. Admin pages, mobile pages, marketing/home, show/edit/new/config pages, and usage/billing/top-up are not covered.
- Nested show-scoped lists (exam attempts, ticket logs) rely on the parent page's help.
- `renderTableTitle()` pages need a category for the title — and therefore the icon — to render.
- A page with no title needs a compact title row before it adopts the panel (§6.4).
- A page with two different titles (index vs show) needs two keys when both adopt it.
- The panel has no video, images, search, or FAQ deep links; add those to the content model only when a real page needs them.

## 11. Definition of done (per page)

- [ ] Entry exists in `PAGE_HELP` and respects the copy budget; every `en` has a `vi`.
- [ ] The icon sits directly after the title (or in the documented mode), inside the title row.
- [ ] The bullets were verified against the page; if the page disagreed, the copy was fixed first.
- [ ] Every English string has a Vietnamese entry in `helpers/dictionary.js`; no `vi` or `{ en, vi }` remains in `content.js`.
- [ ] Any in-body explainer banner that only restated the purpose is removed.
- [ ] The page's row exists in `spec/features/companies/page_help_spec.rb` and is green.
- [ ] The page's own index spec is green.
- [ ] No raw palette classes; `bin/check_colors --strict` is clean.
- [ ] All Page Help strings resolve through the central dictionary (English in `content.js`, Vietnamese in `helpers/dictionary.js`); no page-scoped registration is used.
- [ ] Section 9 rollout status is `Live`.
- [ ] No raw keys, IDs, JSON, or hardcoded paths in the panel.
