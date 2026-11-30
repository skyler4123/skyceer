# Skyceer Sidebar System

> **Status**: Live. Sidebar control is **FE-only** — per-employee favourites and
> manual group open-state live in the browser's localStorage. Static structure lives in
> `sidebar_items.js`; company-level **Quick Links groups** live in the company's
> active sidebar `CompanySetting` and render from the client cache (§7).
> Group auto-open is resolved from the current URL by `sidebar_paths.js` (§2.1).

## 1. Architecture

| File | Responsibility |
|------|----------------|
| `app/javascript/controllers/companies/sidebar_items.js` | Registry — `sidebarGroups()` + `SIDEBAR_ITEMS` are the static structural source of truth (render order, icons, hrefs, `comingSoon`/`locked` flags) |
| `app/javascript/controllers/companies/sidebar_quick_links.js` | Reader — Quick Links groups from the client-cache active sidebar `CompanySetting` (`business_type: sidebar_groups`), key namespacing (`custom_` / `custom_item_`), `javascript:` URL rejection |
| `app/javascript/controllers/companies/sidebar_storage.js` | localStorage helpers — favourites + manual open-group state, per employee (company + user) |
| `app/javascript/controllers/companies/sidebar_paths.js` | URL resolver — maps the current pathname to the most specific sidebar item(s) and their group(s) |
| `app/javascript/controllers/companies/sidebars/show_controller.js` | Renderer — Favourites section + Quick Links groups (after Operations, before My Profile) + collapsible `<details>` static groups + star toggles (`Companies_Sidebars_ShowController`, identifier `companies--sidebars--show`) |
| `app/javascript/controllers/companies/settings/index_controller.js` | Editor — sidebar group/item CRUD (company form → PATCH `CompanySetting`) on the Settings page |
| `app/javascript/controllers/companies/layout_controller.js` | Mounts the sidebar controller inside the `<aside>`; owns the header |

## 2. Slack-style UX

- **Favourites** — always-open section at the top. An item appears here AND in its
  original group (star = shortcut, not a move). Empty state shows the hint
  "Click the star on any item to pin it here".
- **Star toggle** — trailing star button on regular items: filled yellow
  (`font-variation-settings: 'FILL' 1`) when favourited, grey outline otherwise.
  Regular = not `comingSoon` and not in a `locked` (System) group.
- **Groups** — every group renders as `<details>/<summary>` (label only).
  A group opens automatically when the current URL belongs to one of its items.
  URL-driven open state is **ephemeral**: it is not written to localStorage.
  Manual open/close still persists per employee.
- **Search results, favourites, bookmarks, pasted URLs** — all open the owning
  group through the URL resolver. No click handler is attached to search results
  or any other link.
- **Group order** — static groups follow the `sidebarGroups()` list order;
  company Quick Links groups are spread into that list after Operations (before My
  Profile). Top order: General → Operations → Quick Links → My Profile.
- **Coming-soon** groups/items keep the amber badge + tooltip; no star.
- **System group** — `locked: true`; no stars; still collapsible.

### 2.1 URL → group resolution

`sidebar_paths.js` is the single source of truth for “which group owns this
page?”. It reads every item’s `href(cid)` (static items + Quick Links) and
compares it with `window.location.pathname` on every sidebar render. Item
highlighting (`markCurrentPath`) is a separate concern and still matches the
exact pathname only.

Matching rules:

- **Exact or descendant** — `/companies/:id/products` matches
  `/companies/:id/products`, `/companies/:id/products/:id`,
  `/companies/:id/products/:id/edit`, and `/companies/:id/products/new`.
- **Longest path wins** — a specific item beats a parent item. This is why
  `/companies/:id` does not open Settings on every company page.
- **Ties open every matching group** — if two items share the winning path,
  both groups open. This is intentional (a URL can legitimately belong to two
  items, e.g. a Quick Link and the built-in item).
- **Pathname only** — query strings and hashes are ignored.
- **Same origin only** — an external Quick Link never matches an internal page.
- **`exactPath: true`** — opts an item out of descendant matching. The Company
  item (`/companies/:id`) uses it because it is a container URL.

| Current URL | Group that opens |
|---|---|
| `/companies/:id/dashboards` | General (Dashboard item) |
| `/companies/:id/products` | Catalog |
| `/companies/:id/products/:id/edit` | Catalog |
| `/companies/:id/orders` | Sales |
| `/companies/:id/attendance_months/my` | My Profile (more specific than Attendance Months) |
| `/companies/:id/employees/:other_employee_id` | Organization (Employees) |
| `/companies/:id` | Settings (Company item, exact only) |
| `/companies/:id/edit` | none — no sidebar item owns this URL |

## 3. Storage (localStorage)

| Key | Content |
|-----|---------|
| `sidebar_favourites_<company_id>_<user_id>` | JSON array of item keys, e.g. `["products","orders"]` |
| `sidebar_open_groups_<company_id>_<user_id>` | JSON array of open group keys, e.g. `["catalog"]` |

- Legacy per-company keys (`sidebar_favourites_<company_id>`) are migrated once
  on first read when the per-employee key is empty.
- Plain flat keys (same pattern as `open-cache-sidebar` / `languageCode`) — never inside
  `client_cache_data`, so `ClientCacheController.sync()` cannot clobber them.
- **Browser-level by design**: a new browser/laptop starts with empty favourites.
- Corrupt JSON is treated as an empty list (try/catch in `sidebar_storage.js`).
- **URL-driven opens are not stored.** Only a user click on a group summary calls
  `setGroupOpen`, so navigating by URL never mutates the employee’s saved sidebar.

## 4. How to Add a Sidebar Item

1. Add an entry to `SIDEBAR_ITEMS` in `sidebar_items.js` (pick the group, icon, label, href helper).
2. If the group is new, add it to the `sidebarGroups()` list (list order = render order).
3. Add the label (and any new UI strings) to `app/javascript/controllers/helpers/dictionary.js`.
4. Ensure the URL helper exists in `app/javascript/controllers/helpers/url_helpers.js`.
5. Run `bin/rails assets:clobber` and reload.

No backend changes, no routes, no policies — rendering and visibility are FE-only.

### 4.1 URL opening contract (do not add click triggers)

- **The item’s `href(cid)` is also its URL pattern.** Use the helper for the page
  users actually land on. An item pointing at `/companies/:id/products`
  automatically covers `/products/:id`, `/products/:id/edit`, and `/products/new`.
- **A new group works automatically** when at least one of its items has an
  `href`. A group with no items can never open from a URL because there is
  nothing to match.
- **Use `exactPath: true` only for container URLs** that must not match every
  descendant page. The Company item (`/companies/:id`) is the current example.
  Normal resource items must not set it, or their detail pages will not open the
  group.
- **Quick Links:** the saved URL is the pattern. Relative and same-origin
  absolute URLs work; query strings and hashes are ignored; external URLs never
  match. A Quick Link to an existing page therefore opens its custom group when
  that page is visited.
- **If the page URL cannot be expressed by the item’s `href`** (rare alias or a
  page outside the item’s path), extend `sidebar_paths.js` with an explicit match
  and add a feature test. **Never add a click handler to a link just to open a
  group** — the URL resolver owns that behavior.
- **Do not edit `SIDEBAR_ITEMS` hrefs to fake a match.** A wrong href breaks the
  link and the URL opening at the same time.

`sidebar_paths.js` is the only file that should own “URL belongs to group”
logic. The sidebar renderer only consumes `groupKeysForPath(...)`.

## 5. Settings Page

`/companies/:id/company_settings` hosts the **sidebar editor**
(`Companies_CompanySettings_IndexController`): group add/rename/delete, item
name + URL add/edit/delete, one Save → `PATCH /companies/:id/company_settings/:id`
(`Companies::CompanySettingsController#update`) → `clearClientCacheAndReload()` so
the sidebar re-renders from the fresh client cache.

## 6. File Reference

| File | Purpose |
|------|---------|
| `app/javascript/controllers/companies/sidebar_items.js` | Static registry (`Operations` → operation appointments, `Operation Configs` → company-wide Operation metadata) |
| `app/javascript/controllers/companies/sidebar_quick_links.js` | Dynamic reader (active `sidebar_groups` record, key namespacing) |
| `app/javascript/controllers/companies/sidebar_paths.js` | URL → item/group resolver (`matchingItemsForPath`, `groupKeysForPath`) |
| `app/javascript/controllers/companies/sidebar_storage.js` | localStorage helpers |
| `app/javascript/controllers/companies/sidebars/show_controller.js` | Renderer (URL-opened groups + Quick Links groups between Operations and My Profile) |
| `app/javascript/controllers/companies/settings/index_controller.js` | Dynamic Sidebar editor |
| `app/javascript/controllers/companies/layout_controller.js` | Mount point |
| `app/models/company_setting.rb` | `store_accessor :metadata, :sidebar_groups` + shape validation + `active_sidebar` scope + single-active validation |
| `app/controllers/companies/company_settings_controller.rb` | Index (Shell-First JSON) + update (sidebar metadata JSON) |
| `app/controllers/client_cache_controller.rb` | Includes `company_settings` in the company payload |
| `spec/features/companies/layouts/sidebar_spec.rb` | E2E (favourites, groups, persistence, per-employee scoping) |
| `spec/features/companies/layouts/sidebar_search_spec.rb` | E2E (sidebar search, URL-opened index/detail groups, ephemeral URL state) |
| `spec/features/companies/layouts/dynamic_sidebar_spec.rb` | E2E (Quick Links groups between Operations and My Profile, pasted URLs, Quick Links stars, URL-opened Quick Links) |
| `spec/features/companies/settings/dynamic_sidebar_editor_spec.rb` | E2E (editor CRUD → sidebar reflects) |
| `spec/services/seed/dynamic_sidebar_init_spec.rb` | Init record + Admin/Manager grants (retail/hospital/hotel) |
| `docs/CACHE.md` §8 | localStorage key inventory + client-cache payload |

## 7. Dynamic Sidebar (Quick Links)

Company-level shortcuts that render **between** the Operations and My Profile
groups of the built-in sidebar — the user builds their own sidebar without
touching code.

### Storage

One active `CompanySetting` per company per `business_type` (`business_type:
:sidebar_groups`, `workflow_status: :active`, unique `name` per company,
single-active enforced by model validation + partial unique index):

```jsonc
// metadata
{ "sidebar_groups": [
  { "key": "quick-links", "name": "Quick Links", "items": [
    { "key": "pending-orders", "name": "Pending Orders", "url": "/companies/<id>/orders?workflow_status=pending" }
  ] }
] }
```

- `CompanySetting#sidebar_groups` (`store_accessor`) defaults to `[]`; the model
  validates the shape (groups need names, items need name + URL,
  `javascript:` URLs rejected).
- Created empty by every init service (`create_default_dynamic_sidebar`);
  the retail enricher fills one sample group for development. Owners edit it
  on the Settings page; `CompanySetting` CRUD policies ship
  with `Company::DEFAULT_RESOURCE_NAMES`, but `update` is owner-only
  (`CompanySettingsPolicy#update?` → `owner_role?`; Admin/Manager `update`
  grants are `inactive`). A company may hold several sidebar
  records (e.g. drafts) but only the `active` one renders.

### Render

`sidebar_quick_links.js` reads the active sidebar record from `currentSettings()`
(`company_settings` client-cache payload), filters invalid entries, and maps them
to the static item shape (`{ key, group, icon: "link", label, href: (cid) => url, quickLink: true }`):

- Group keys are namespaced `custom_<slug>`, item keys `custom_item_<slug>` —
  favourites + open-group localStorage entries can never collide with static
  keys, so Quick Links items star/unstar exactly like normal items (same
  `data-sidebar-star` button, same Favourites section).
- Labels + hrefs are `escapeHtml`'d at render (user-controlled strings);
  `markCurrentPath()` compares pathnames only, so pasted query params never
  break highlighting. Corrupt metadata renders as no Quick Links groups.
- Quick Link URLs also participate in URL-based group opening. The custom group
  opens when the current pathname matches the item URL (§2.1); query params are
  ignored and external URLs never match.
- Groups keep their metadata array order inside the Quick Links slot. A company
  with no Quick Links groups simply reads General → Operations → My Profile → …

### Editing

The Settings-page editor keeps group/item state locally (inputs sync on
`input`, structure re-renders on add/remove so focus is never lost) and saves
with `PATCH CompanySetting` (`FormData` with indexed
`company_setting[metadata][sidebar_groups][i]…` brackets, normalized server-side like
the TableConfig JSONB pattern) → `clearClientCacheAndReload()` with the
server's message. `CompanySetting touch: true` bumps `company.updated_at`, so the
version cookie resyncs the cache on reload — every employee sees the new
Quick Links.

---

*See also: `docs/CACHE.md` (localStorage conventions), `docs/LANGUAGE.md` (translate rules).*
