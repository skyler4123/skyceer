# Page Help Panels

> **Status:** Live. Signed-in, web-only, client-side only.
> **First adopter:** Help Center at `/companies/:company_id/company_tickets` — the info icon after the "Support Tickets" title.
> **Rule of thumb:** the panel is a signpost (what/why/how + links), not an article. Long explanations belong in the FAQ.

## 1. What it is, and why

Skyceer has many company pages. A new employee can recognise the page they need (Employees) but not the supporting pages around it (Roles, Permissions), and nothing on a page says what it owns or where to go next.

The Page Help panel puts a small `info` icon after a page title. Clicking it opens one short card:

1. **What the page is** — one purpose sentence.
2. **How it works** — up to three short rules or consequences the user would otherwise learn by breaking something.
3. **Related** — two to four links to the pages users usually need next.

It replaces in-body explainer banners, which consume vertical space and cannot always be shortened enough to fit.

## 2. Files

| File | Responsibility |
|---|---|
| `app/javascript/controllers/page_help/content.js` | Single source of truth: one entry per page keyed by page key |
| `app/javascript/controllers/helpers/page_help_helpers.js` | `pageHelp(key)` renders the trigger + `<template>` panel, registers page copy once |
| `app/javascript/controllers/popover_controller.js` | Shared click popover: template source, outside click, `Esc`, focus, viewport clamping |
| `app/javascript/controllers/helpers/dictionary.js` | Shared chrome strings only: "About this page", "How it works", "Related" |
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

- **Trigger:** `button[data-popover-trigger]`, `aria-label="About this page"`, `aria-haspopup="dialog"`, `aria-expanded` synced by the controller.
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
| Related | 2–4 links | The pages users need *next*, not every page in the group |

- **Do not duplicate the FAQ.** If the answer needs detail, steps, numbers, or examples, it belongs in `docs/FAQ.md`; the panel links to it.
- **One owner per concept.** A label, rule, or default has one home. If the panel and a page/FAQ disagree, the page/FAQ wins and the panel is the bug.
- Write for a first-week user: no internal terms, no storage keys, no raw status codes.
- No raw JSON, IDs, or property slot names (see `AGENTS.md` UI rules).

## 5. Content model

`app/javascript/controllers/page_help/content.js`:

```js
export const PAGE_HELP = {
  company_tickets: {
    purpose: {
      en: "Ask Skyceer support for help and track every request until it is resolved.",
      vi: "Gửi yêu cầu hỗ trợ tới Skyceer và theo dõi mọi yêu cầu cho đến khi được giải quyết."
    },
    how: [
      { en: "New tickets start as Only me; switch to Everyone to share them.", vi: "..." }
    ],
    links: [
      {
        label: { en: "New Ticket", vi: "Tạo Phiếu Mới" },
        icon: "add",
        path: (companyId) => Helpers.new_company_company_ticket_path(companyId)
      }
    ]
  }
}
```

- `icon` is a Material Symbols name (`add`, `menu_book`, `notifications`, …).
- `path` receives the current company id and returns a plain href. Reuse `Helpers.*_path`; never hardcode a URL.
- Every `en` must have a `vi`. A missing `vi` is a bug, not a fallback plan.

## 6. Adding help to another page

1. Pick the key: the sidebar key when the page has one (`roles`, `permissions`, `employees`, `property_mappings`, …), otherwise a stable route-based key.
2. Add the entry to `PAGE_HELP` following the budget in §4.
3. In the page's Stimulus controller, call the helper right after the title, inside the existing title row:

   ```js
   <h2 class="text-lg font-bold text-foreground">${translate("Roles")}</h2>
   ${pageHelp("roles")}
   ```

4. Add a feature scenario (see §8) and run it.
5. Update the rollout table in §9.

If the page title is inside a `justify-between` row, wrap the title and helper in a `flex items-center gap-2` container so the icon sits next to the text, not against the action button.

## 7. Translation

- Page copy is authored as `{ en, vi }` and registered through `registerDictionary()` on first render — the same page-scoped pattern as the FAQ. This keeps per-page strings out of the global dictionary.
- Shared chrome ("About this page", "How it works", "Related") lives in `app/javascript/controllers/helpers/dictionary.js`.
- Reuse existing dictionary keys for link labels when they already exist ("New Ticket", "Browse FAQ", "Notifications"). Registered entries never override global ones.

## 8. Testing

Feature specs are the proof (`docs/TEST_PRIORITY.md`). The Help Center spec is the template:

```ruby
scenario "explains the page from the title help icon" do
  visit company_company_tickets_path(company)

  expect(page).to have_selector("button[aria-label='About this page']", wait: 10)
  find("button[aria-label='About this page']").click

  expect(page).to have_selector("[data-popover-panel]", wait: 5)
  expect(page).to have_content(/how it works/i)

  within("[data-popover-panel]") do
    expect(page).to have_link("Browse FAQ", href: company_faq_path(company))
  end
end
```

Cover, per page: icon visible, panel opens with the purpose copy, the panel's links have the right hrefs, outside click closes, `Esc` closes and returns focus. Send `Esc` with `page.driver.browser.action.send_keys(:escape).perform` — targeting `<body>` steals focus first. No `sleep` (`docs/FLAKY_TESTS.md`).

Run: `IS_LOCAL=true bundle exec parallel_rspec -n 14 spec/features/companies/<page>_spec.rb`

## 9. Rollout

| Page | Key | Status |
|---|---|---|
| Help Center | `company_tickets` | Live |
| Roles | `roles` | Next |
| Permissions | `permissions` | Next |
| Employees | `employees` | Queued |
| Dynamic Properties | `property_mappings` | Queued |
| Categories | `categories` | Queued |
| Imports | `imports` | Queued |
| Branches | `branches` | Queued |
| Departments | `departments` | Queued |

Roles and Permissions go first because they are the pair new users cannot tell apart. When writing them, link `roles` → Permissions and `permissions` → Roles.

## 10. Limits / out of scope

- Only pages that render their own title use the panel; headers, modals, show pages, admin pages, and mobile pages are not covered.
- A page with two different titles (index vs show) needs two keys when both adopt it.
- The panel has no video, images, search, or FAQ deep links; add those to the content model only when a real page needs them.

## 11. Definition of done (per page)

- [ ] Entry exists in `PAGE_HELP` and respects the copy budget.
- [ ] `${pageHelp("<key>")}` sits directly after the title, inside the title row.
- [ ] Any in-body explainer banner for that page is removed.
- [ ] Feature spec covers open, copy, link hrefs, outside click, `Esc` + focus return.
- [ ] No raw palette classes; `bin/check_colors --strict` is clean.
- [ ] Shared chrome strings stay in the global dictionary; page strings stay page-scoped.
- [ ] Section 9 rollout status updated.
