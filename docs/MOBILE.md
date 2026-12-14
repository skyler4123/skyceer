# Skyceer Mobile (Hotwire Native)

Shell-First mobile pages inside the Android Hotwire Native shell. Every page
response is only a mount `<div>`; a mobile Stimulus controller hydrates it from
the same URL as `.json`. Tenant pages are scoped to the company in the URL
(`/mobile/companies/:company_id/*`); the staff workspace lives at
`/mobile/admin/*` with no company scope. The native app owns the bottom
navigation: five employee tabs after an employee sign-in, three staff tabs
after a staff sign-in.

> Feature parity, pending work, and the Android shell audit live in
> [`docs/MOBILE_FEATURE_MATRIX.md`](MOBILE_FEATURE_MATRIX.md).

---

## 1. Routes and pages

| Route | Controller#action | Hydrated by |
|---|---|---|
| `GET/POST /mobile/sign_in` | `Mobile::SessionsController#new/create` | `Mobile_Sessions_NewController` |
| `DELETE /mobile/sign_out` | `Mobile::SessionsController#destroy` | redirect |
| `GET /mobile/companies/:company_id/home` | `Mobile::Companies::HomeController#index` | `Mobile_Companies_Home_IndexController` |
| `GET /mobile/companies/:company_id/notifications` | `Mobile::Companies::NotificationsController#index` | `Mobile_Companies_Notifications_IndexController` |
| `GET /mobile/companies/:company_id/employee` | `Mobile::Companies::EmployeesController#show` | `Mobile_Companies_Employees_ShowController` |
| `GET /mobile/companies/:company_id/attendance_month` | `Mobile::Companies::AttendanceMonthsController#show` | `Mobile_Companies_AttendanceMonths_ShowController` |
| `GET /mobile/companies/:company_id/operations` | `Mobile::Companies::OperationsController#index` | `Mobile_Companies_Operations_IndexController` |
| `GET /mobile/companies/:company_id/operations/pos/:operation_id` | `Mobile::Companies::Operations::PosController#show` | shared `Companies_Operations_Pos_ShowController` |
| `GET /mobile/companies/:company_id/operations/booking/:operation_id` | `Mobile::Companies::Operations::BookingController#show` | shared `Companies_Operations_Booking_ShowController` |
| `GET /mobile/companies/:company_id/operations/reception/:operation_id` | `Mobile::Companies::Operations::ReceptionController#show` | shared `Companies_Operations_Reception_ShowController` |
| `GET /mobile/companies/:company_id/operations/store_manager/:operation_id` | `Mobile::Companies::Operations::StoreManagerController#show` | shared `Companies_Operations_StoreManager_ShowController` |
| `GET /mobile/companies/:company_id/operations/inventory/:operation_id` | `Mobile::Companies::Operations::InventoryController#show` | shared `Companies_Operations_Inventory_ShowController` |
| `GET /mobile/companies/:company_id/payroll/unlock` | `Mobile::Companies::PayrollUnlocksController#new` | `Mobile_Companies_PayrollUnlocks_NewController` |
| `POST /mobile/companies/:company_id/payroll/unlock` | `Mobile::Companies::PayrollUnlocksController#create` | native POST → redirect / 422 shell |
| `GET /mobile/companies/:company_id/payroll` | `Mobile::Companies::PayrollsController#show` | `Mobile_Companies_Payrolls_ShowController` |
| `GET /mobile/companies/:company_id/attendance_requests/new` | `Mobile::Companies::AttendanceRequestsController#new` | `Mobile_Companies_AttendanceRequests_NewController` |
| `POST /mobile/companies/:company_id/attendance_requests` | `Mobile::Companies::AttendanceRequestsController#create` | native POST → redirect / 422 shell |
| `POST /mobile/companies/:company_id/attendances` | `Mobile::Companies::AttendancesController#create` | native POST → redirect |
| `GET/POST /mobile/admin/sign_in` | `Mobile::Admin::SessionsController#new/create` | `Mobile_Admin_Sessions_NewController` |
| `GET /mobile/admin/home` | `Mobile::Admin::HomeController#index` | `Mobile_Admin_Home_IndexController` |
| `GET /mobile/admin/profile` | `Mobile::Admin::ProfilesController#show` | `Mobile_Admin_Profiles_ShowController` |
| `GET /mobile/admin/tickets` | `Mobile::Admin::TicketsController#index` | `Mobile_Admin_Tickets_IndexController` |
| `GET /mobile/admin/tickets/:id` | `Mobile::Admin::TicketsController#show` | `Mobile_Admin_Tickets_ShowController` |

Every GET route above also accepts `.json`, which returns the page payload —
except the two admin ticket routes, which render only the HTML shell and hydrate
from the existing `/admin/company_tickets(.json)` API (one ticket serializer).

> **Adding a new operation console?** Follow `docs/OPERATION_PAGES.md` §8. The
> mobile route, policy, `shell_html`, Operations-list link, and orientation tests
> are part of the same deliverable as the web page. The mobile console shell must
> mount the shared web Stimulus controller; do not create a mobile-only operation
> controller.

`Mobile::Companies::BaseController` resolves the employee through
`current_user.employees.find_by!(company_id: params[:company_id])`. A company
the user does not belong to returns `404`; the stored company id on the device
is never treated as authorization. The `.json` payload uses the same resolution,
so a multi-company user always hydrates the employee for the company in the URL.

### Authorization

Company-level screens use ABAC: Operations, the mobile POS page and the mobile
reception/store manager/inventory consoles require `Operation` read, Notifications require
`Notification` read, and attendance requests require `AttendanceRequest` create.
POS, Booking, Reception and Store Manager additionally resolve an active branch
appointment; Inventory resolves an active warehouse appointment. Every console
checks `Operation#accessible_by?` before rendering the shell. Self-service screens (Home, Profile, Attendance month, Payroll/unlock,
check-in) are membership-scoped instead: the controller always resolves
`@employee` from `current_user` + `company_id`, so they can only reach the
signed-in employee's own records. Payroll still requires the password unlock
before its data is rendered.

Existing companies seeded before the `Operation` grant was added need a re-seed (or
a policy-appointment backfill) before staff roles can open the Operations tab;
new companies receive it from their init service.

The staff workspace (`/mobile/admin/*`) is not company-scoped. It requires
`User#platform_staff?` (`super_admin`/`admin` role **and** an allowlisted
staff email — `docs/AUTHENTICATION.md` §9); signed-out
visitors are redirected to `/mobile/admin/sign_in`, signed-in non-staff users get
`404`. Staff tickets are the cross-company pool from
`Admin::CompanyTicketsController`, so staff see every company's tickets
regardless of the tenant visibility rule. `SuspendedCompanyConcern` does not run
on admin pages.

### Suspended company block

`Mobile::Companies::SuspendedCompanyConcern` runs after mobile authorization on
every `/mobile/companies/:company_id/*` page. A company with
`workflow_status: suspend` gets a `403` mobile-layout notice (“top up on the
web”); mobile has no top-up flow. Mobile sign-in is not company-scoped and
stays reachable. See
`docs/CREDIT_DEDUCTION.md` §5.2.

### Native auth gate

`android/.../SignInActivity` is the launcher and has no bottom navigation. It
loads `/mobile/sign_in`. After a successful employee sign-in, Rails redirects to
`/mobile/companies/:company_id/home`; after a staff sign-in it redirects to
`/mobile/admin/home`. The activity stores the persona (`mode`) plus the company
id for employees in `SharedPreferences` (`MobileSessionStore`) and starts
`MainActivity`.

`MainActivity` builds the tab roots from the stored persona:

```
client mode (5 tabs)                     admin mode (3 tabs)
/mobile/companies/<id>/home              /mobile/admin/home
/mobile/companies/<id>/notifications     /mobile/admin/profile
/mobile/companies/<id>/employee          /mobile/admin/tickets
/mobile/companies/<id>/attendance_month
/mobile/companies/<id>/operations
```

The tab bar is visible when the URL has a company id or a non-sign-in
`/mobile/admin/*` path. `MainActivity` shows it as soon as its tabs load (the
activity only exists for an authenticated persona). A persona change restarts
the shell with a cleared task. Either sign-in URL or `/mobile/home` returns to
`SignInActivity` and clears the stored values.

Payroll is no longer a tab. It is opened from the employee Profile through the
password gate and is protected server-side by a five-minute unlock.

Leaving the Profile tab, or putting the app in the background, clears the
Profile back stack so payroll cannot reappear without a fresh password
confirmation.

On `/mobile/sign_in` or a `404`, `MainActivity` clears the stored id and
returns to `SignInActivity` with a cleared task. Company ids are UUIDs
(PostgreSQL `uuidv7`), not numeric ids.

---

## 2. Shell

Native activities:

| Activity | Purpose |
|---|---|
| `SignInActivity` | Launcher; loads `/mobile/sign_in`; no bottom navigation; stores the persona (employee company id or staff mode) from the post-login redirect. |
| `MainActivity` | Authenticated shell; builds 5 employee tabs or 3 staff tabs from the stored persona; clears the employee Profile stack on tab exit/background; returns to sign-in on auth loss. |

Each persona inflates its own host layout: `res/layout/activity_main.xml`
(five employee `NavigatorHost`s) and `res/layout/activity_main_admin.xml`
(three staff hosts). Hotwire Native resolves every inflated host by id and
throws `IllegalStateException("No configuration found for NavigatorHost")` when
one has no tab, so the layouts and `MobileTabs` must stay in sync
(`MobileTabsLayoutTest`). A persona change restarts the shell with a cleared
task, so the other layout is inflated and no host is restored from the old
persona's state.

`app/views/layouts/mobile.html.erb` (employees) and
`app/views/layouts/mobile_admin.html.erb` (staff) share
`app/views/mobile/shared/_head.html.erb`:

- `viewport-fit=cover` + `pt-[env(safe-area-inset-top)]` on the sticky header.
- `data-user-avatar` on `<body>` (from `current_user.avatar`); the sticky header
  renders it in the top-right Profile circle, with the employee's initials as the
  fallback when no avatar is set.
- Dark-mode pre-paint from `localStorage["darkmode"]` (same key as desktop).
- Inter (body) / Plus Jakarta Sans (headings) and Material Symbols Outlined, loaded from Google Fonts.
- Global flash rendering (`mobile/shared/_flash`) before `yield`.
- WebSocket data attributes when `@channels` is present. The staff layout does
  **not** mount `client-cache`: a super_admin's client cache payload contains
  every company with all nested configuration. Staff pages show UTC.

**Shell-First contract.** Every mobile page action responds to two formats:

- `html` renders `render_mobile_shell(json_url: …)`: a single
  `<div class="min-h-dvh bg-background" data-controller="mobile--…" data-json-url="…">`.
  `Mobile::BaseController#render_mobile_shell` derives the Stimulus identifier
  from `controller_path` + `action_name` (the same derivation as the desktop
  `stimulus_controller` helper), so the shell can never drift from the JS file
  path.
- `json` renders the page payload from a private `*_payload` method. No screen
  content is rendered server-side.

The page controller fetches `data-json-url` in `connect()`, renders the screen
with the shared helpers, and shows a retry state when the fetch fails. A page
that mounts a shared web console (the five operation consoles) keeps its existing
`shell_html` div with the ids that controller needs; every other page uses
`render_mobile_shell`.

Avatar upload uses a plain `<input type="file">` rendered by the shared
`avatar()` helper. Hotwire Native 1.3.2 ships a `FileChooserDelegate`, so the
Android app opens the system picker without any native code.

Failed native form POSTs (sign-in, payroll unlock, new request) re-render the
same shell with HTTP 422 plus `data-errors` and `data-values`. The page controller
renders the errors inline and restores what the user typed (passwords are never
restored).

The only server-rendered screens left are the layout-level `_flash` partial and
`mobile/shared/suspended.html.erb` (the 403 boundary, which has no data and no
page controller).

Page chrome and formatting live in
`app/javascript/controllers/helpers/mobile_helpers.js`: header (language switch,
theme toggle, signed-in avatar with initials fallback), avatar, stat tile, empty
state, month nav, fetch-error state, greeting, initials, duration, 12-hour times,
dates/months, money, attendance/payroll badges, and employee/business-type
labels. Reused as-is: `Helpers.form`, `Helpers.fetchJson`, `Helpers.timeFormat`,
`Helpers.formatMoney`, `translate`, `toast`.

Mobile time display follows `docs/TIME_DISPLAY.md`: the wire carries ISO UTC,
and `mobileTime` renders it in the company timezone (`company.utc_offset` when
present, otherwise `currentCompany().timezone`). `mobileDate`/`mobileWeekday`/
`mobileShortDate`/`mobileMonthLabel` treat date-only values as calendar dates
and never shift them. The mobile layout mounts the `client-cache` controller so
`currentCompany()` is available for the company timezone.

The header language switch uses the shared `language` controller mounted on the
mobile layout (`data-controller="… language"`). It writes
`localStorage.languageCode` and the `language_code` cookie — the same stores as
web — then refreshes the UI; every Shell-First screen resolves copy through
`translate()` on hydration, and server-rendered copy (flash banners, `<html
lang>`) follows the cookie. The menu markup is
`Helpers.languageOptionsHTML()` in `ui_helpers.js`, shared with the web header.

In a browser the controller falls back to `window.location.reload()`. In the
Android shell, each bottom tab owns a WebView, so the controller calls
`SkyceerMobile.reloadTabs()` instead. `MainActivity#onNavigatorReady` injects that
bridge into each tab WebView, and `MainActivity#reloadTabsForLanguageChange`
refreshes every loaded tab's current destination
(`Navigator#currentDestination.refresh`).
The current page stays on its route, and tabs that have not loaded yet pick up
the new language when first opened. See `android/.../SkyceerMobileBridge.kt`.

Small Stimulus controllers live in `app/javascript/controllers/mobile/`:
`theme`, `flash`, `password_visibility`, `clock`, `copy`,
`character_counter`, `select_nav`. They are local UI only — no JSON calls.

Page controllers live under
`app/javascript/controllers/mobile/companies/<resource>/<action>_controller.js`
and `app/javascript/controllers/mobile/sessions/new_controller.js`. Their
identifiers come from the file path (`mobile--companies--home--index`),
matching `render_mobile_shell`.

---

## 3. Data contract

Every value is read from persisted data. If the schema has no value yet, the
screen shows an empty/dash state instead of fabricated content.

The `.json` sibling of each GET page is the data contract. It carries raw values
only — ids, enum keys, ISO timestamps, cents, minutes and seconds. JS owns the
formatting and copy, so the server never ships a second representation of the
same screen. Errors use `{ errors: [...] }` (plural array) per
`docs/API_ERROR_FORMAT.md`.

| Screen | Payload |
|---|---|
| Sign-in | `email` (kept after a failed attempt), errors |
| Home | employee/company/branch/code, company UTC offset, company switcher, check-in state and every check-in time, geofence-required flag, today's shift/logs, monthly attendance totals, overtime, pending requests, paid-leave balance and pending days, latest published company announcement |
| Notifications | every subscribed notification (name, description, severity, created_at) |
| Profile | name/code/type/roles/category, signed-in avatar, email, phone, company, branch, departments, next shift, monthly attendance, group managers, contract renewal (`expiration_date`), Payroll entry point |
| Attendance | month summary (worked/present/absent/overtime), daily in/out/duration/status/recorded method, prev/next month and whether next is disabled |
| Operations | every accessible operation appointment for the company: Operation name/code/type, branch or warehouse location, operation workflow status, appointment workflow status; POS operations expose an **Open POS** action, Booking operations expose **Open Booking**, Reception operations expose **Open Reception**, Store Manager operations expose **Open Store Manager**, and warehouse Inventory operations expose **Open Inventory** |
| POS | Shell-First page mounted by `Companies_Operations_Pos_ShowController`; the controller hydrates products, services, categories, payment methods, cart, receipt and customer lookup from the existing web JSON endpoint |
| Booking | Shell-First page mounted by `Companies_Operations_Booking_ShowController`; the controller hydrates the real facility timeline, outside-window tags, KPIs, category cards, inspector, host/customer reservation form, upcoming check-ins and caps from the existing web JSON endpoint; it posts conflict-checked reservations, customer search, extend/end/cancel and prints the day run sheet |
| Reception | Shell-First page mounted by `Companies_Operations_Reception_ShowController`; the controller hydrates guest-linked visits, pre-registrations, hosts, facility rooms, parcels, non-visit appointments and the scheduled shift from the existing web JSON endpoint, and posts walk-in/pre-register/advance/parcel/notify actions |
| Inventory | Shell-First page mounted by `Companies_Operations_Inventory_ShowController`; the controller hydrates the four warehouse KPIs, the server-paged stock ledger, inbound/outbound records, the open/last cycle count and supplier/warehouse reference data from the existing web JSON endpoints, and finishes receive, transfer/export, adjust, reorder and count actions in-console |
| Payroll unlock | signed-in user's password; success sets a five-minute server-side unlock for the current company |
| Payroll | month, status/step, period start/end/days, disbursement date, month options, worked hours, present days, overtime minutes, salary/allowance/overtime/deductions/net amounts, currency, tax percent; only after password confirmation |
| New request | employee/branch, defaults, business types, group managers listed from `EmployeeGroup#manager` (owner fallback), errors and submitted values after a failed POST |
| Staff sign-in | `email` (kept after a failed attempt), errors |
| Admin Home | staff name/role, open/unassigned/urgent ticket counts, company count, five latest tickets (id, name, company, requester, status, priority, updated_at) |
| Admin Profile | name, email, phone, username, system_role, avatar, errors |
| Admin tickets | Reused `/admin/company_tickets(.json)`: pool list with filters/pagination/open_count; detail with description, comments, logs, attachments; assign/resolve/close/reopen/comment actions |

Rules:

- There are no hardcoded mobile sample values. Every value in the payload comes
  from the database, the session, or a Ruby constant.
- Payroll money is computed by `Payrolls::GenerateService` from the employee's
  monthly salary/allowance and the attendance month, then persisted on
  `payrolls`.
- Paid leave is read from `AttendanceBalance` + approved/pending `AttendanceLeave`
  rows. The mobile app only displays it today; there is no leave form.
- Company notices are published `Document` records (`business_type:
  announcement`) linked to the employee through
  `DocumentEmployeeAppointment`.
- Do not invent geofence validation, SSO/biometrics, QR scanning, payslip
  downloads, a mobile profile editor, or general attachment uploads — the avatar
  uploader is the only exception. Disable or omit anything else instead of
  shipping dead controls.
- Activity feeds show real `AttendanceLog` rows only; use the empty state
  instead of fabricated leave/payslip events.
- Admin Home counts are live queries (open count reuses
  `CacheKeyService.admin_open_ticket_count`). Staff ticket data is never
  re-serialized for mobile; the admin ticket API is the single owner.
- Staff pages render times with `Helpers.utcTime`; `mobileTime` /
  `currentCompany()` belong to company-scoped pages only.

---

## 4. Flows

**Page load** — the HTML request returns the shell; the page controller fetches
`data-json-url` and renders. A failed fetch replaces the shell content with a
retry state (never a blank screen). Turbo restores may reuse an empty shell, but
`connect()` always hydrates it again.

**Forms** — sign-in, payroll unlock and the new-request form submit natively
(`data-turbo="false"`). Success keeps the existing redirect + flash. A validation
failure returns HTTP 422 with the same shell plus `data-errors` and `data-values`;
the page controller renders the errors inline and restores the submitted values.
Check-in and sign-out are also native form posts, so their redirects and flashes
are unchanged.

**Check-in** — `POST /mobile/companies/:company_id/attendances` captures the
device GPS fix in the Home page's Stimulus controller and submits it as
`attendance[latitude]`, `attendance[longitude]`, and `attendance[accuracy]`
with the existing native form POST. The controller resolves the employee from
the URL company and passes the coordinates to `Attendance::CheckInService`:

- When the employee's branch has an `AttendanceConfig`, the fix is required and
  the haversine distance must be within `allowed_radius_meters`; a missing fix
  gets `"Location is required to check in."`, an out-of-range fix gets
  `"You are outside the allowed check-in area."`. The failed request creates no
  `AttendanceLog`.
- When the branch has no config (or the employee has no branch), the check-in
  still succeeds and the fix is recorded when available.
- Mobile passes `require_scheduled_shift: false`, so an employee without a
  scheduled shift can still clock in.
- Successful logs store `latitude`, `longitude`, and the metadata fields
  `gps_accuracy_meters` and `geofence_distance_meters`. Every tap creates
  another check-in; the home punch card lists every check-in time for the
  company-local day, using the company's timezone offset.

The form warns when location is required and shows a red toast if permission is
denied, location services are off, the fix times out, or the origin is not
secure. Browser geolocation requires a secure origin: loopback and HTTPS qualify,
a LAN IP or `http://10.0.2.2:3000` does not. For dev, run
`adb reverse tcp:3000 tcp:3000` and build with `-PskyceerBaseUrl=http://127.0.0.1:3000`,
or use an HTTPS dev host. There is still no checkout or break action in this
namespace.

**Attendance request** — the form posts `attendance_date`, `business_type`,
`check_in_time`, `check_out_time`, and `reason` to
`/mobile/companies/:company_id/attendance_requests`. The controller combines the
date + times into `check_in`/`check_out`, forces the employee/company/branch
from the URL employee, sets `pending`, and:

- success → redirect back to `new` with a flash toast (stays on the
  new-request screen);
- validation failure → `422` shell with `data-errors`/`data-values`; the page
  controller renders the inline errors and keeps the typed values.

Attachments and approver assignment are not modelled.

**Payroll access** — the only normal entry point is the Payroll button on
Profile. Every tap opens `/payroll/unlock`, even while an unlock is still
active. `POST /payroll/unlock` verifies the current user's password, stores
`mobile_payroll_unlock_company_id` and `mobile_payroll_unlock_expires_at` in the
session, then redirects to Payroll. Direct Payroll URLs without a valid unlock
redirect back to the gate. The unlock is scoped to one company, expires after
`MOBILE_PAYROLL_UNLOCK_WINDOW` (5 minutes), and is cleared on sign-out.

**Month browsing** — attendance uses `?month=YYYY-MM` with prev/next links that
preserve the company id. Payroll uses a `<select>` whose option values are full
company-scoped URLs (`mobile--select-nav` navigates on change). If the unlock
has expired, the next payroll request returns to the password gate with the
selected month preserved.

**Staff sign-in** — `/mobile/admin/sign_in` uses the same shell and native POST
as the employee form with staff copy. Valid staff credentials create the session
and redirect to `/mobile/admin/home`; a valid employee account returns `422`
“This account does not have Skyceer staff access.”; invalid credentials return
`422` “Invalid email or password”. The employee form links to it, and the staff
form links back. `/mobile/sign_in` renders the employee form (instead of
redirecting) when a signed-in user has no employee record, so staff can switch.

**Admin tickets** — the list hydrates from
`/admin/company_tickets.json?status=&unassigned=1&page=` and is refreshed by
native pull-to-refresh (no polling, no search). Opening a ticket renders the
shell with the ticket's company channel authorized in the WebSocket token; the
page subscribes to `company_ticket_commented` and
`company_ticket_status_changed`, matches the envelope's ticket id, and refetches
the admin detail JSON. Comments, pick up, resolve, close, reopen and reply with
one PNG/JPEG (≤2MB) or Excel (≤1MB) file post to the existing admin endpoints.
The client mirrors the attachment rule through `ticket_helpers.js`; the server
remains authoritative. A deleted ticket renders the shell plus the inline error
state (never `404`) so the native shell does not treat it as auth loss.

**POS** — `GET /mobile/companies/:company_id/operations/pos/:operation_id`
is Shell-First: the response contains only a mount `<div>` with
`data-controller="companies--operations--pos--show darkmode"` plus the company
and operation ids. The shared POS Stimulus controller fetches the web JSON
endpoint (`/companies/:company_id/operations/pos/:operation_id.json`) and renders
the catalog, cart, payment and receipt. The same controller now sells services,
uses the company currency/tax snapshot, applies discount codes, voids a pending
order, prints the receipt slip, and supports the server-enforced terminal lock.
The Operations card links with the chosen appointment's `branch_id`; without it
the resolver falls back to the employee's branch. Tablet layout is width-driven:
below `lg` the order panel stacks under the catalog, at `lg` and above they sit
side by side. Limits: no offline queue, order history, thermal printer, or
price override.

**Booking** — `GET /mobile/companies/:company_id/operations/booking/:operation_id`
uses the same Shell-First contract:
`data-controller="companies--operations--booking--show darkmode"` plus the
company, operation and employee identifiers. The shared booking controller
hydrates from `/companies/:company_id/operations/booking/:operation_id.json`
and posts instant reservations to the web endpoint. The layout is width-driven
for both orientations: phone and tablet portrait stack the timeline above the
inspector/reservation panels; landscape tablet at `lg` places the timeline
beside the inspector column. The current-time needle remains visible in the
timeline in both orientations.

**Reception** — `GET /mobile/companies/:company_id/operations/reception/:operation_id`
uses the same Shell-First contract:
`data-controller="companies--operations--reception--show darkmode"` plus the
company, operation and employee identifiers. The shared reception controller
hydrates from `/companies/:company_id/operations/reception/:operation_id.json`
and posts walk-in, pre-register, arrive/mark-inside/check-out/reopen, parcel,
parcel-notify and host-notify actions. It prints one visit badge in the browser
(the same print root as web). The layout is width-driven for both orientations:
phone portrait stacks the queue and coordination panels; tablet portrait keeps a
single column; landscape tablet at `xl` puts the queue beside the
rooms/appointments/parcels panels.

**Store Manager** — `GET /mobile/companies/:company_id/operations/store_manager/:operation_id`
uses the same Shell-First contract:
`data-controller="companies--operations--store-manager--show darkmode"` plus the
company, operation and employee identifiers. The shared store manager controller
hydrates from `/companies/:company_id/operations/store_manager/:operation_id.json`
and renders the same branch-day console as web: invoice sales KPIs, the
server-filtered fulfilment queue with mark ready/hand over, shelf alerts with
transfer/purchase actions, cashier cards, branch-clock hourly orders, the real
on-duty roster, the date control and the close sheet with print. The layout is
width-driven for both orientations: phone and tablet portrait stack the
fulfilment/replenishment column above the cashier/hourly/roster column;
landscape tablet at `lg` places the two columns side by side. Tables scroll
horizontally inside their cards instead of widening the page.

**Inventory** — `GET /mobile/companies/:company_id/operations/inventory/:operation_id`
uses the same Shell-First contract:
`data-controller="companies--operations--inventory--show darkmode"` plus the
company, operation and employee identifiers. Inventory is warehouse-scoped, so
the Operations list links with the appointment's `warehouse_id`; without it the
resolver falls back to a warehouse under the employee's branch. The shared
inventory controller hydrates from
`/companies/:company_id/operations/inventory/:operation_id.json` and renders
the four KPI cards, the server-paged stock ledger, inbound/outbound records and
the cycle-count card. The same controller posts the receive/transfer/export/
adjust/reorder/count actions. The layout is width-driven for both orientations:
phone and tablet portrait stack the ledger column above the side stacks;
landscape tablet at `lg` places the two columns side by side. Tables scroll
horizontally inside their cards instead of widening the page.

---

## 5. Styling

- Default Tailwind classes only, Tailwind v4, no config file.
- Responsive: phone-first; use `md:` (tablet) and `lg:` (desktop) to widen
  containers (`max-w-lg md:max-w-2xl lg:max-w-4xl xl:max-w-5xl`) and to
  upgrade grids (`md:grid-cols-3`, `md:gap-4`). Never ship a phone-only
  fixed width on tablet breakpoints.
- Semantic tokens only: `bg-card`, `text-foreground`, `text-muted-foreground`,
  `border-line`, `bg-primary`, `text-danger`, `bg-success/10`, … Never raw
  palette classes (`bg-white`, `text-slate-500`) and never `dark:` on a themed
  color — the CSS variable switches itself. `bin/check_colors --strict` scans
  both `app/javascript` and `app/views`.
- Every card/tile has a border or distinct background in light **and** dark.
- Every clickable has `cursor-pointer`.
- No HTML bottom tab bar; the native shell provides it.
- Safe-area is the only arbitrary-value exception:
  `pt-[env(safe-area-inset-top)]` and the flash offset.

---

## 6. Tests

```bash
docker compose exec web bundle exec parallel_rspec -n 12 \
  spec/features/mobile \
  spec/requests/mobile
```

Coverage:

| File | Covers |
|---|---|
| `spec/features/mobile/sign_in_spec.rb` | form, password toggle, invalid/valid auth, company-scoped redirect, sign-out |
| `spec/features/mobile/home_spec.rb` | dashboard data, paid leave, company notice, check-in, company switcher, dark toggle, auth redirect |
| `spec/features/mobile/language_spec.rb` | header switch order, EN/VI persistence, translated home/profile copy, translated attendance badges, native bridge dispatch |
| `spec/features/mobile/check_in_spec.rb` | log creation, employee/company stamping, multiple check-ins, company-local day/timezone |
| `spec/features/mobile/employee_info_spec.rb` | Profile title, sections, avatar change/rejection, Payroll gate entry, group managers/contract, disabled editor, back/sign-out |
| `spec/features/mobile/attendance_month_spec.rb` | summary, daily rows, prev/next, empty state |
| `spec/features/mobile/operations_spec.rb` | current-company operation list, another company's records hidden, empty state, auth |
| `spec/features/mobile/pos_spec.rb` | Shell-First hydration, catalog, add-to-cart, ORDER/payment/receipt, Operations link, non-POS operations, missing appointment |
| `spec/features/mobile/booking_spec.rb` | Shell-First hydration, Operations link, tablet portrait/landscape layouts, real facility/booking data |
| `spec/features/mobile/reception_spec.rb` | Shell-First hydration, Operations link, phone portrait, tablet portrait/landscape layouts, walk-in check-in, non-reception operations |
| `spec/features/mobile/store_manager_spec.rb` | Shell-First hydration, Operations link, phone portrait/landscape, tablet portrait/landscape layouts, real sales/stock/roster data |
| `spec/features/mobile/inventory_spec.rb` | Shell-First hydration, Operations link, phone portrait/landscape, tablet portrait/landscape layouts, real stock ledger data |
| `spec/features/mobile/payroll_spec.rb` | password gate, every-entry prompt, wrong password, status, real money amounts, timesheet link, disabled payslip, month switch |
| `spec/features/mobile/attendance_request_spec.rb` | valid submit, group managers, validation errors, future date, auth |
| `spec/features/mobile/admin/sign_in_spec.rb` | staff link, non-staff rejection, no-employee employee-form error |
| `spec/features/mobile/admin/home_spec.rb` | staff sign-in landing, real counts, recent tickets, empty state |
| `spec/features/mobile/admin/profile_spec.rb` | account fields, role label, sign out |
| `spec/features/mobile/admin/tickets_spec.rb` | cross-company pool, unassigned filter, detail navigation, reply, pick up, resolve, attachment rejection |
| `spec/features/mobile/admin/ticket_websocket_spec.rb` | live comment refresh through the ticket company channel |
| `spec/requests/mobile/admin/sessions_controller_spec.rb` | shell/JSON, staff redirect, non-staff 422, invalid credentials, signed-in staff |
| `spec/requests/mobile/admin/home_controller_spec.rb` | shell + payload, open counts, non-staff 404, signed-out redirect |
| `spec/requests/mobile/admin/profiles_controller_spec.rb` | shell + payload, non-staff 404, signed-out redirect |
| `spec/requests/mobile/admin/tickets_controller_spec.rb` | list/detail shells, reuse of the admin JSON URL, missing ticket shell 200, gates |
| `spec/requests/mobile/attendances_controller_spec.rb` | check-in, multiple check-ins, cross-tenant 404 |
| `spec/requests/mobile/home_controller_spec.rb` | shell-only response, company-local check-in state and UTC offset |
| `spec/requests/mobile/payrolls_controller_spec.rb` | gate redirect, correct/incorrect password, five-minute expiry, no data leak |
| `spec/requests/mobile/attendance_requests_controller_spec.rb` | pending create, permission failure, cross-tenant 404 |
| `spec/requests/mobile/pos_controller_spec.rb` | Shell-First response, missing/inactive appointment redirect, non-POS 404, cross-tenant 404 |
| `spec/requests/mobile/reception_controller_spec.rb` | Shell-First response, missing/inactive appointment redirect, non-reception 404, cross-tenant 404 |
| `spec/requests/mobile/store_manager_controller_spec.rb` | Shell-First response, missing/inactive appointment redirect, non-store-manager 404, cross-tenant 404 |
| `spec/requests/mobile/inventory_controller_spec.rb` | Shell-First response, missing/inactive appointment redirect, non-inventory 404, cross-tenant 404 |
| `spec/requests/mobile/company_scoping_spec.rb` | member access (shell + JSON), cross-tenant 404, malformed company id |
| `spec/requests/mobile/shell_first_spec.rb` | shell-only HTML plus JSON payload for notifications, operations, attendance month and profile |
| `spec/requests/mobile/sessions_controller_spec.rb` | sign-in shell, empty JSON payload, invalid credentials (errors + email), valid redirect |

The native shell has its own JVM tests (`cd android && ./gradlew :app:testDebugUnitTest`):
`CompanyUrlTest` covers URL parsing, and `MobileTabsLayoutTest` asserts that
each persona layout declares exactly its tab hosts — the invariant whose
violation crashes `MainActivity` with
`IllegalStateException: No configuration found for NavigatorHost`.

Native date/time inputs are unreliable through Selenium `send_keys`; the
request feature spec sets them through the DOM with `set_native_field`.

---

## 7. Known limitations / next

- Multi-employee/company switching is still first/last used; the tenant picker
  is not wired. The URL structure already supports a picker.
- No checkout, break, Wi-Fi SSID, mock-location detection, request attachments,
  leave-request form/history, announcement management UI, or payslip/PDF
  download. Payroll money and seeded leave/notice data are real; the remaining
  items are not modelled yet.
- Geofence validation uses the WebView geolocation API, so it needs a secure
  origin (HTTPS or `127.0.0.1`). A branch without an `AttendanceConfig` is not
  geofenced; managers must configure one. A poor-accuracy fix is stored but not
  rejected.
- Operations is a read-only operation-appointment list with built actions for
  POS, Booking, Reception and Store Manager branch appointments and Inventory
  warehouse appointments. Other operation types, filtering, and other actions
  are not built yet.
- Mobile POS reuses the web POS page: it has no mobile-specific order list,
  receipt printing, or offline mode. The POS page's Orders link still points at
  the web Orders page.
- Mobile/tablet Reception reuses the web reception console; there is no native
  visitor/parcel workflow, offline queue, or label-printer integration. Badge
  print is the browser print of one visit.
- Mobile/tablet Store Manager reuses the web store manager console, including
  mark ready/hand over, shelf transfer/purchase, the close sheet and browser
  print; there is no native register/cash-drawer or door-sensor integration, and
  the footfall line says the sensor is not connected.
- Mobile shell copy lives in `dictionary.js` and renders through `translate()`;
  the signed-in header switches EN/VI with the same `localStorage.languageCode`
  and `language_code` cookie as web. Missing entries fall back to the English
  key, so add the entry whenever a string moves or changes. Sign-in, the five
  shell-mounted operation console top bars, Android tab labels and the suspended
  banner have no switch; server-rendered copy (including flash banners) follows
  the cookie when one is present.
- A language switch refreshes every loaded tab's current destination. Unsaved
  form input in another tab is discarded; tabs not loaded yet pick up the new
  language when first opened.
- `/mobile/home` is not a server route. The Android `CompanyUrl.isMobileHome`
  check is therefore dormant; sign-in either redirects to the member's company
  home or back to `/mobile/sign_in`.
- A suspended company sees a 403 page on mobile; there is no mobile top-up flow
  yet, so recovery happens on the web.
- No HTML tab bar; browser-only users navigate through Home quick actions.
- Payroll is deliberately absent from Home and the bottom tabs. The only entry
  point is Profile, followed by the password gate.
- The Android shell stores the last company id (and persona) in
  `SharedPreferences`. They are routing hints only; the server checks
  membership/role on every request.
- The staff workspace is v1 triage: no ticket search, no staff-wide live channel
  for the pool list (pull-to-refresh only), no push, no ticket creation from
  mobile, and no profile editing beyond the avatar. The ticket detail is the
  live surface.
- Staff pages are not translated by a separate dictionary; every new string uses
  the same `translate()` entries as web.

---

## 8. File map

```
app/views/layouts/mobile.html.erb
app/views/layouts/mobile_admin.html.erb
app/views/mobile/shared/_head.html.erb
app/views/mobile/shared/_flash.html.erb
app/views/mobile/shared/suspended.html.erb
app/controllers/mobile/{base,sessions}_controller.rb
app/controllers/mobile/companies/
app/controllers/mobile/companies/operations/{pos,booking,reception,store_manager,inventory}_controller.rb
app/controllers/mobile/admin/{base,sessions,home,profiles,tickets}_controller.rb
app/controllers/concerns/application_controller/staff_websocket_concern.rb
app/javascript/controllers/helpers/mobile_helpers.js
app/javascript/controllers/helpers/mobile_admin_helpers.js
app/javascript/controllers/helpers/ticket_helpers.js
app/javascript/controllers/mobile/companies/{home,notifications,employees,attendance_months,operations,payrolls,payroll_unlocks,attendance_requests}/
app/javascript/controllers/mobile/admin/{sessions,home,profiles,tickets}/
app/javascript/controllers/mobile/sessions/new_controller.js
app/javascript/controllers/mobile/{theme,flash,password_visibility,clock,copy,character_counter,select_nav}_controller.js
android/.../SignInActivity.kt
android/.../MainActivity.kt
android/.../MobileTabs.kt
android/.../SkyceerWebFragment.kt
android/.../SkyceerMobileBridge.kt
android/.../MobileSessionStore.kt
android/.../CompanyUrl.kt
android/app/src/main/res/layout/activity_main.xml
android/app/src/main/res/layout/activity_main_admin.xml
android/app/src/test/java/com/example/skyceerandroid/MobileTabsLayoutTest.kt
spec/features/mobile/
spec/requests/mobile/
```
