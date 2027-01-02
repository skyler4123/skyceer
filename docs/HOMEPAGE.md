# Homepage System

> **Status**: Live (2026-11-24). Static SEO marketing page + live multi-tenant
> demo console. Brand is **"The app"** (not "ERP"). English at `/`,
> Spanish at `/es`, French at `/fr`, Indonesian at `/id`, Vietnamese at `/vi` (last); all are server-rendered.

---

## 1. Overview

The homepage (`/` for English, `/es` for Spanish, `/fr` for French, `/id` for Indonesian, `/vi` for Vietnamese, `HomeController#index`) is
the public marketing face: a condensed landing page (hero, one interactive
console deck, five console cards, three pricing-benefit cards, industry bento,
final CTA, slim footer). It is intentionally the only page built this way:

| Property | Homepage | App pages |
|----------|----------|-----------|
| Server HTML | Identical signed-out markup for **everyone** (SEO) | Shell-First shells hydrated per user |
| Auth UI | JS-rendered pages (`/sign_in`, `/sign_up`) + client-side header swap | Server-known session |
| Dynamic numbers | Demo ticker (fake data, visibly a mockup) | Real JSON APIs |
| HTTP caching | Browser-private, 1 hour (§7) | Not cached |

---

## 2. Architecture

```
GET /      → HomeController#index, locale :en
GET /vi    → HomeController#index, locale :vi
GET /es    → HomeController#index, locale :es
GET /fr    → HomeController#index, locale :fr
GET /id    → HomeController#index, locale :id
  │  static signed-out HTML (both header blocks, §3)
  │  Rails I18n strings from config/locales/home.<locale>.yml
  │  Cache-Control: private, max-age=3600 + Vary: Cookie (§7)
  ▼
Browser
  ├── home--index connects
  │     ├── cookie says signed in? ──yes──▶ hide #header-guest, show #header-signedin
  │     │                                    (avatar paints when client cache arrives)
  │     ├── switch demo panels (aria-pressed + [data-tenant-panel])
  │     └── start 2s demo ticker (Intl currency formatting)
  └── ClientCacheController syncs client_cache_data in the background
```

Locale routing is constrained to `PUBLISHED_LOCALES` (`en`, `es`, `fr`, `id`, `vi` — Vietnamese last). `/en`,
`/es/`, `/fr/`, `/id/`, and `/vi/` 301 to their canonical forms; any other locale segment is a 404. There is
no IP or `Accept-Language` redirect. Auth pages remain English in this scope;
the homepage switcher writes `localStorage.languageCode` and the shared
`language_code` cookie so the signed-in app UI and server-rendered copy follow an
explicit language choice.

Rules:

- **No server `is_signed_in?` branching on this page.** The ERB ships both
  header states; the Stimulus controller picks one from the `is_signed_in`
  cookie. This is what makes the response cacheable (§7).
- **No modal auth on this page.** Sign-in/sign-up live on dedicated
  JS-rendered pages (§5). The last modal (`Companies_NewModal`) was moved to
  `/companies/new` (§6); no `*_modal_controller.js` remains under `home/`.
- **All bait CTAs are plain anchors** (`/sign_up`, `/sign_in`) — crawlable
  and working without JS. The only form is the final CTA, a GET to
  `/sign_up?email=` for prefill.

---

## 3. Section Inventory & Anchor Map

| # | Section | Anchor | Notes |
|---|---------|--------|-------|
| 1 | Header | — | `#header-guest` (visible) + `#header-signedin` (`hidden`, §9); locale switcher (`English` / `Tiếng Việt`) |
| 2 | Hero | — | Trust badge, H1 (single on page), dual CTA cluster, trust row, demo deck |
| 3 | Demo deck | `#interactive-preview` | Workspace bar, four business tabs, three snapshot metrics, four server-rendered panels (§4) |
| 4 | Five consoles | `#consoles` | POS / Booking / Reception / Inventory / Store Manager cards |
| 5 | Fair economics | `#pricing` | Three benefit cards (free starter credits, action-based charges, transparent usage) |
| 6 | Industry bento | `#industries` | Copy + industry pills + four image cards |
| 7 | Final CTA | — | GET form → `/sign_up?email=` |
| 8 | Footer | — | Slim: logo, isolation pill, Solutions/Pricing/Sign In/Create Account, shared copyright bar |

Header nav links: Solutions → `#consoles`, Pricing → `#pricing` (labels
localized). Sections carrying anchors use `scroll-mt-*` for the sticky header
offset. The footer links to the JS-rendered Privacy Policy (`/privacy`) and
Terms of Service (`/terms`) pages (EN/ES/FR/ID/VI per the current language, Markdown in
`config/legal/{en,es,fr,id,vi}/*.md` served by `LegalController` JSON); there are no Docs links.

---

## 4. Live Demo Console

The deck is a **mockup with live-feeling numbers** — explicitly demo data, not
account data, and it must keep a visible **“Demo preview · Sample data”** label
so no visitor mistakes the numbers or rows for account data.

| Piece | Behavior |
|-------|----------|
| Business tabs | Four buttons (POS, Reception, Booking, Inventory). `switchTenant` flips `aria-pressed` and toggles one server-rendered `[data-tenant-panel]` per tab; all panel copy lives in the ERB/locales, never in JS |
| Snapshot metrics | Today's Sales ticks (2s, +$45–165); Credits Balance and Active Consoles are static demo values |
| No-JS fallback | The POS panel is visible; the other three ship `hidden`. Every number is server-rendered |
| Ticker | `tick()` in `home/index_controller.js` updates `[data-live="sales"]` only; skips when the tab is hidden |
| Reduced motion | `prefers-reduced-motion: reduce` renders the deck but never starts the ticker |
| Cleanup | `disconnect()` clears the interval (no leaks across Turbo navigations) |
| Charts | **None on this page.** ApexCharts is still pinned for `companies/dashboards`; the homepage does not import it |

Per-action credit amounts are intentionally absent from the demo rows: they
would contradict `RESOURCE_USAGE_RATES`. The deck shows actions, not prices.

Server-rendered initial values (`$14,820.00`, `8,450`, …) double as the no-JS
fallback and the spec anchors (`[data-live="sales"]`, `[data-tenant-panel]`).

---

## 5. Auth Pages (`/sign_in`, `/sign_up`)

JS-rendered Shell-First pages — the modal markup, minus modal chrome:

| Item | Detail |
|------|--------|
| Routes | `get "sign_in" → sessions#new`, `get "sign_up" → registrations#new` (same helpers as the POSTs) |
| Actions | Shell-First (`format.html { render html: "", layout: true }`); `redirect_if_signed_in → root_path` on both `new` actions |
| Controllers | `sessions/new_controller.js` (`Sessions_NewController`), `registrations/new_controller.js` (`Registrations_NewController`) — Google OAuth form, divider, email form (`form[role="sign-in-form"]` / `form[role="sign-up-form"]`, `data-turbo="false"` full POST), cross-links, logo-home link |
| Failure redirects | Back to their own page (`sign_in_path` / `sign_up_path` with alert) — keeps auth flashes off the homepage cache entry |
| Success | Unchanged: redirect `/` with notice (flash forces `expires_now` there, §7) |
| Prefill | Signup reads `?email=` (final-CTA handoff) |
| Gotcha | `SessionsController::OmniauthConcern` runs an auth filter on every action — `new` **must** stay in its skip list or guests 302 (this bit once) |
| Caching | None (per-session CSRF meta in the layout — same rule as §7) |

---

## 6. Company Page (`/companies/new`)

The New Company modal had exactly one caller (the homepage), so it moved
whole: `companies/new_modal_controller.js` **deleted**,
`companies/new_controller.js` (`Companies_NewController`) renders the same
form as a centered page card (same fields, same `translate()` keys, same
`POST /companies` endpoint and redirects; Cancel is a back-to-`/` link).
Homepage "New Company" is a plain `<a href="/companies/new">`, shipped
`hidden` and revealed client-side for company owners and accounts with no
company yet (`syncRoleLinks()` — §9); `CompaniesController#new` / `#create`
enforce the server rule `User#can_create_company?` (members of existing
companies are redirected back with an alert).

### 6.1 First-company launch control

`MAX_COMPANY_OWNERS` (`config/initializers/constants.rb`, default `10`) caps
self-serve owner growth. It applies only to the first-company branch: an
account with no accessible company is refused once the number of
`company_owner` accounts reaches the cap. The refusal redirects to the
localized homepage (`/` or `/vi`, never the referrer) with the
`companies.creation_closed` flash, rendered by the shared `#alert` bar.

| Rule | Behavior |
|------|----------|
| What counts | One slot per `company_owner` **user**, not per company; one owner with several companies consumes one slot |
| Sign-up | Never blocked — a pending account simply cannot create its first company while the door is closed |
| Existing owners | Not subject to this global cap; capped per owner instead by `MAX_COMPANIES_PER_OWNER` (§6.2) |
| Company members / customers | Unchanged `"You are not authorized to perform this action."` |
| Admin / super admin | Unchanged (admin portal, not this flow) |
| System companies | Do not promote their user to `company_owner` (`system_owned`), so they do not count |
| Close completely | Set `MAX_COMPANY_OWNERS = 0` |
| Open more | Raise the number (100, 200, …) and deploy; `0` is a hard close |
| Lowering the limit | Existing owners and companies are untouched; only new first companies stop |
| Exactness | Soft throttle — simultaneous first-company creations can overshoot by a few; no DB lock |

Operator check (Rails console):

```ruby
User.where(system_role: :company_owner).count
```

The same gate changes the no-company "Go to Dashboard" alert to
`redirect.companies.no_company_closed`, so a fresh account is not told to
create a company it cannot create (`RedirectController#companies`).

### 6.2 Per-owner company cap

`MAX_COMPANIES_PER_OWNER` (`config/initializers/constants.rb`, default `3`)
caps how many companies one owner account can have. It applies to
`company_owner` accounts in `User#company_creation_block_reason`
(`:company_limit`), and a `Company` create validation
(`Company#owner_company_limit`) backstops every other creation path
(seeds, system companies, future callers) — the admin portal has no
company-create endpoint.

| Rule | Behavior |
|------|----------|
| What counts | The owner's kept companies (`user.companies`), any `workflow_status` — **active, suspended, and disabled all count**; discarded companies do not |
| Refusal | Localized homepage with the `companies.creation_limit_reached` flash (count interpolated from the constant) for HTML; 403 `{errors: [...]}` for JSON — same treatment as §6.1 |
| Homepage link | Stays visible for owners by role (§9); the click lands home with the limit flash, mirroring §6.1 |
| Updates | Renaming/updating an existing company at the cap is never blocked (create-only, both layers) |
| Raise | Edit `MAX_COMPANIES_PER_OWNER` and deploy |
| Exactness | Soft cap — simultaneous creations can overshoot by a few; no DB lock (same as §6.1) |

> After deleting any Stimulus controller file, run `bin/rails assets:clobber`
> **then** `bin/rails tailwindcss:build` — clobber wipes the Tailwind build
> and feature specs render unstyled (invisible `hidden` blocks) until it is
> rebuilt.

---

## 7. Caching Contract (read before touching)

`HomeController#index`:

```ruby
if flash.any?
  expires_now
else
  expires_in 1.hour, public: false
  response.headers["Vary"] = "Cookie"
end
```

| Rule | Why |
|------|-----|
| `private, max-age=3600` — browser cache only | Repeat visits are instant per browser |
| **Never `public`** | The layout embeds a per-session CSRF token that modal/page forms submit. A shared copy serves one user's token to everyone → mass 422s; tokens also go stale across sign-out. Verified the hard way. |
| `Vary: Cookie` | Cookie change (sign-in/out) = cache miss = fresh fetch; same-session revisits hit |
| `expires_now` on flash | Post-auth landings carry one-time notices — never cache a response carrying one |
| Locale in the URL | `/` and `/vi` are separate browser cache entries; do not add `Vary: Accept-Language` |
| `Content-Language` | Set by `HomeController#set_content_language` after the locale is resolved |
| Language cookie does not change content | Homepage copy stays URL-only (`/` en, `/vi` vi). The `language_code` cookie only drives app requests and the no-company redirect destination; it must never pick the homepage copy. |

Do **not** switch this page to `public` or a shared CDN cache without a separate
CSRF-free layout. The layout embeds a per-session CSRF token and the controller
may delete stale session cookies, so a shared copy would leak per-user values.

---

## 8. SEO Rules

- Static crawlable HTML — all content (including demo initial values) is in
  the server response; no JS required to read the page.
- Exactly one H1; page `<title>`, meta description, OG/Twitter tags, and
  canonical via the layout's `content_for(:title)` / `content_for(:head)` slots.
- `<html lang="<%= I18n.locale %>">` and `Content-Language` follow the active
  locale (`en` or `vi`).
- Each locale is self-canonical: `/` for English, `/vi` for Vietnamese. The
  canonical origin is `CANONICAL_BASE_URL` (`config/initializers/constants.rb`),
  never the request host. The default is `https://skyceer.com`; set
  `CANONICAL_BASE_URL` to the confirmed production origin before launch.
- Every locale emits reciprocal `hreflang` links for `en`, `vi`, and
  `x-default` (→ `/`). `/sitemap.xml` carries the same set with `xhtml:link`
  alternates; `/robots.txt` points at the sitemap.
- OG/Twitter metadata and JSON-LD (`Organization`, `WebSite`,
  `SoftwareApplication`) are server-rendered in the active locale. No ratings
  or reviews are invented.
- CTAs are anchors (`/sign_up`, `/sign_in`, `#interactive-preview`), never
  JS-only buttons — except in-page actions (tenant tabs, chart), which carry
  no SEO weight.
- The language switcher uses real `<a>` links with `hreflang`/`lang`, endonyms,
  and `aria-current="page"`; it never redirects automatically.

### 8.1 Content claims contract (mandatory)

The homepage is marketing, not a roadmap. Every claim must map to a shipped
route, service, model, or operation console.

| Rule | Why |
|------|-----|
| **No certification/compliance claims** without documented evidence (SOC 2, HIPAA, GDPR, SLA, encrypted backups). | TODO #78/#82/#84/#97 leave these unbuilt; a claim is a legal risk. |
| **No feature claims from `docs/TODO.md` items marked ❌ or 🟡.** Check the item before writing the copy. | The 100-item gap audit is the source of truth. |
| **No hardcoded prices or credit rates.** Read from `CREDIT_RATES` / `SIGNUP_PROMO_CREDITS` or omit the number. | The page previously quoted `$0.012/credit`, contradicting the constants by ~1,200×. |
| **No monthly refill, shared credit pool, spend caps, or auto-refill claims.** | Credits are a one-time promo (`SIGNUP_PROMO_CREDITS`); there is no refill job and no spend-limit feature in the wallet. |
| **No paid top-up claims while the routes are placeholders.** | `Companies::TopUpsController` uses mock gateways; the flow is not live. |
| **Demo numbers must be visibly labeled.** | `docs/HOMEPAGE.md` §4: the console is a mockup, not account data. |
| **No dead `href="#"` links.** Point at a real anchor or remove the link. | Dead links imply pages that do not exist. |
| **Compliance copy changes need a matching code/doc change first.** | The page follows the product, not the other way around. |
| **Localized copy passes the same claim review.** | Translation must not strengthen a claim, invent a certification, or change pricing/currency. Vietnamese copy needs native B2B review before launch; Spanish, French, and Indonesian copy are machine-translated and likewise need native review before launch. |

---

## 9. Header Swap Mechanics

Static ERB ships `#header-guest` (visible) + `#header-signedin` (`hidden`,
containing Go to Dashboard (`#header-dashboard-link`), New Company
(`#header-new-company-link`), Referral (`#header-referral-link`, `/system_referral`,
`hidden`), Admin Dashboard (`#header-admin-link`,
`hidden`), and the `home--header--authentication` avatar mount). On connect,
`home/index_controller.js#renderSignedInHeader` checks the synchronous
`Helpers.isSignedIn()` cookie — if set, it hides guest and shows signed-in.
No waiting on the client cache (an earlier version gated on `currentUser()`
arrival and flaked on sync timing); the avatar helper renders a placeholder
until the cache arrives, matching every other page. `syncRoleLinks()`
polls `currentUser()` once the cache arrives: `admin` / `super_admin`
reveals the admin link and hides dashboard + new-company + referral; `company_owner` —
or any account that belongs to no company yet (`currentCompanies()` empty,
e.g. fresh signups) — reveals New Company (shipped `hidden` in the ERB, like
the admin link), and an actual `company_owner` additionally reveals the
Referral link (system referral program, owner-only); members of existing companies (`company_employee` /
`company_customer`) keep only Go to Dashboard. The endpoint enforces the
same rule via `User#can_create_company?` (§6). An account with no accessible
company that clicks Go to Dashboard (`/redirect/companies`) is redirected to the
homepage in the language chosen by the `language_code` cookie — `/vi` with a
Vietnamese alert, or `/` with an English alert. It has no dashboard yet and must
create its first company; New Company is already revealed for that account.
While `MAX_COMPANY_OWNERS` closes that door (§6.1), the link stays visible and
the click lands on the homepage with the `companies.creation_closed` flash; an
owner at the `MAX_COMPANIES_PER_OWNER` cap (§6.2) gets the same visible-link
behavior with the `companies.creation_limit_reached` flash; the
Go to Dashboard alert switches to `redirect.companies.no_company_closed` so it
does not tell the account to create a company it cannot create. The homepage
locale itself stays URL-driven; the cookie only chooses which homepage the
redirect targets.

The layout's shared flash bar (`#notice` / `#alert`) renders in normal flow
at the top of `<body>`, so it pushes the page down instead of overlaying it.
The homepage header is `sticky top-0` — it starts below the flash and pins
to the viewport top once the flash scrolls away — and its wrapper uses
`overflow-x-clip` (`overflow-x-hidden` would make the wrapper a scroll
container and break `position: sticky`).

---

## 10. Testing

| Spec | Coverage |
|------|----------|
| `spec/features/homepage_spec.rb` | Static header links + `href`s, swap to signed-in header, avatar, sign-out, dashboard nav (with a company, and the no-company alert in English and Vietnamese), company page flows (owner reveal + manager-employee gating; flash pushes the header down, header stays pinned on scroll), fresh account at the owner cap keeps New Company and sees the closed flash with no form, sales tick (Capybara-waited, never `sleep`), panel switch, five console cards, three benefit cards, four industry cards, visible demo label |
| `spec/requests/redirect_controller_spec.rb` | Go to Dashboard redirect: company → `company_dashboards_path`; no company → `/` + English alert; vi cookie → `/vi` + Vietnamese alert; unsupported cookie → English fallback; closed first-company door → closed alert |
| `spec/features/homepage_locales_spec.rb` | English↔Spanish↔French↔Indonesian↔Vietnamese switcher, `/es`, `/fr`, `/id`, and `/vi` HTML lang, localized hero, logo locale, `languageCode` + `language_code` cookie sync, localized demo labels |
| `spec/features/authentication_spec.rb` | Signup/signin submit via pages, email prefill, signed-in redirects away |
| `spec/features/sign_in_flash_spec.rb` / `sign_up_flash_spec.rb` | Success flashes, failure stays on auth page with alert, session persists across reload |
| `spec/features/global_session_cache_spec.rb` / `omniauth_spec.rb` | Session lifecycle + Google OAuth, starting at `/sign_in` |
| `spec/requests/home_spec.rb` | `private` + `max-age=3600` + `Vary: Cookie` on clean GET, static-markup anchors, no unbuilt certification/API claims, non-cacheable flash response, sign-up still succeeds at the owner cap (POSTs use the forgery-disable wrapper — CSRF is on in test env) |
| `spec/requests/home_locales_spec.rb` | `/`, `/es`, `/fr`, `/id`, and `/vi` canonical/hreflang/Content-Language, private cache, `/en` + trailing-slash redirects, invalid locale 404, sitemap, robots, JSON-LD |
| `spec/i18n/home_locale_completeness_spec.rb` | `home.*` key parity and non-blank values in every published locale |
| `spec/requests/companies_controller_spec.rb` | `GET /companies/new` shell for owners/new accounts, redirect + JSON 403 for company members, redirect for guests; `POST /companies` guard blocks members (no self-promotion); owner cap blocks a fresh account (HTML + vi redirect + JSON 403) without promoting it, while an existing owner still creates |

House patterns this page depends on: `bin/parallel_rspec`
(never bare `rspec` for verification), navigation-before-content assertions
(`FLAKY_TESTS.md` §8), `assets:clobber` → `tailwindcss:build` after
controller deletion (§6).

---

## 11. File Reference

| File | Purpose |
|------|---------|
| `app/controllers/home_controller.rb` | `index` — locale switch, static render, cache headers, flash guard; `sitemap`/`robots` |
| `app/helpers/home_helper.rb` | Canonical URLs, hreflang set, OG locale, JSON-LD, demo number formatting |
| `app/views/home/index.html.erb` | Entire page: localized head tags, dual header, all 8 sections, footer |
| `app/views/home/sitemap.xml.erb` / `robots.text.erb` | Published locale sitemap and robots |
| `config/locales/home.en.yml` / `home.vi.yml` | Server-rendered homepage copy |
| `config/initializers/constants.rb` | `CANONICAL_BASE_URL`, `PUBLISHED_LOCALES`, `LANGUAGE_NAMES`, `OG_LOCALES`, `MAX_COMPANY_OWNERS` (first-company gate, §6.1), `MAX_COMPANIES_PER_OWNER` (per-owner cap, §6.2) |
| `app/javascript/controllers/home/index_controller.js` | Header swap, role-gated links, demo panel switch, sales ticker |
| `app/javascript/controllers/home/language_controller.js` | Syncs `localStorage.languageCode` + `language_code` cookie on explicit switcher click |
| `app/javascript/controllers/home/header/authentication_controller.js` | Avatar-only slot inside `#header-signedin` |
| `app/javascript/controllers/sessions/new_controller.js` | Sign-in page form |
| `app/javascript/controllers/registrations/new_controller.js` | Sign-up page form (+ `?email=` prefill; Terms/Privacy acceptance boxes + optional marketing box, server-gated in `RegistrationsController#create`) |
| `app/javascript/controllers/legal/privacy_controller.js` / `terms_controller.js` + `helpers/legal_content.js` (shell) + `helpers/markdown_helpers.js` | Privacy Policy / Terms of Service pages (EN/VI Markdown in `config/legal/{en,vi}/*.md` served by `LegalController` JSON; versions mirror `PRIVACY_POLICY_VERSION` / `TERMS_POLICY_VERSION`; Terms carry the tenant DPA as Annex A and the subscription-cancellation / no-refund credit rules) |
| `app/javascript/controllers/companies/new_controller.js` | Company creation page form |
| `app/controllers/sessions_controller.rb` | `new` shell + `create` (failures → `sign_in_path`) |
| `app/controllers/registrations_controller.rb` | `new` shell + `create` (failures → `sign_up_path`) |
| `app/controllers/companies_controller.rb` | `new` shell + `create` (owner/master-account guarded via `User#can_create_company?`; first-company door by `MAX_COMPANY_OWNERS`, per-owner cap by `MAX_COMPANIES_PER_OWNER`) |
| `app/controllers/concerns/sessions_controller/omniauth_concern.rb` | Auth filter — `new` must stay skipped |
| `config/routes.rb` | Locale root, `/en` redirect, `/sitemap.xml`, `/robots.txt`, `GET /sign_in`, `GET /sign_up` |
| `config/importmap.rb` | `apexcharts` pin (@5.3.6); controllers auto-registered via `pin_all_from` |

---

*See also: `docs/CACHE.md` (client cache + `Vary` semantics), `docs/AUTHENTICATION.md`
(session lifecycle), `docs/DASHBOARD_PATTERN.md` (Shell-First + controller
registration), `docs/MODAL_PATTERN.md` (the pattern auth/company UI left),
`docs/STYLING_GUIDELINES.md` (dark mode, `cursor-pointer`, single-line
classes), `docs/LANGUAGE.md` (server-side homepage i18n vs client app dictionary),
`docs/FLAKY_TESTS.md` (no-`sleep`, navigation-first assertions),
`docs/PARALLEL_TESTS.md` (how to run the suite).*
