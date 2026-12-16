# Authentication System

## 1. Architecture

the authentication session caching uses the **`sync_cache` pattern**: local SQLite reads for all requests, with Redis pub/sub only for write/delete invalidation across instances.

### Cache Tiers

| Tier | Store | Backend | Scope | What It Stores |
|------|-------|---------|-------|----------------|
| **Sync cache** | `Rails.sync_cache` | Solid Cache + Redis pub/sub | Cross-cluster | Miscellaneous cached scalars (e.g., cookie cache version) |

### Data Flow Diagram

```
                    ┌──────────────────────────────────────────┐
                    │         Rails.sync_cache                 │
                    │  (Solid Cache SQLite + Redis pub/sub)    │
                    │                                          │
                                                                                                    │  - Permissions hashes                    │
                    └──────────────────┬───────────────────────┘
                                       ▼
                             ┌─────────────────┐
                             │   PostgreSQL DB  │  (fallback for sync_cache misses)
                             └─────────────────┘
```

### How It Works

1. Authentication now uses **normal database lookups** (`Session.find_by`, `User.find_by`) — the custom `cached_*` attribute-cache layer has been removed.
2. `Rails.sync_cache` is still used for other scalar values (e.g., the cookie cache version in `CookieConcern`), but not for session/user/company/employee records.

---

## 2. Request Authentication Flow

Every authenticated request goes through this pipeline:

```
HTTP Request
    │
    ▼
set_current_request_details
    └─ Current.user_agent = request.user_agent
    └─ Current.ip_address = request.ip
    │
    ▼
set_current_session                                    ←── KEY METHOD
    │
    ├─ Read cookies.signed[:session_token] (HTTP-only, signed)
    │
    ├─ Normal DB lookup
    │   └─ Session.find_by(id: token)
    │       ├─ nil (session deleted / not found)
    │       │   └─ cleanup_invalid_session(token)
    │       │   └─ return (not authenticated)
    │       │
    │       └─ Session record → continue
    │
    └─ Current.session = session_record
    │
    ▼
authenticate
    └─ cookies[:is_signed_in].present? AND Current.session.present?
        ├─ FALSE → redirect_to root_path
        └─ TRUE  → proceed to controller action
```

### Key Design Decisions

| Decision | Rationale |
|----------|-----------|
| No per-request Redis calls | All reads hit local SQLite. Redis pub/sub only on session create/destroy. |
| Normal DB lookups | Session/User records loaded via `find_by` (no custom cached_* layer) |
| TTL via local cache expiry | `CACHE_DEFAULT_EXPIRY` (1 hour) — stale entries are evicted automatically by Solid Cache |

### Route guards

Controllers add their own `before_action` on top of `authenticate`:

| Route | Guard | Denied behavior |
|-------|-------|-----------------|
| `/jobs` (Mission Control dashboard) | `JobsController#require_super_admin` — signed-in `platform_super_admin?` (the `super_admin` role **and** an allowlisted email, §9) only, then the engine's HTTP Basic auth (`MISSION_CONTROL_USER` / `MISSION_CONTROL_PASSWORD`) | Signed out → `/sign_in`; signed in without qualifying staff access (including plain `admin`) → `/`; missing Basic credentials → `401` |

`JobsController` skips `:authenticate` because that guard redirects to `root_path`, which inside the mounted engine resolves back to the dashboard. Its guard uses `main_app.root_path` / `main_app.sign_in_path` so the redirects leave the engine.

---

## 3. Session Lifecycle

### Creation (Sign-in)

When a user signs in:

```
1. user.sessions.create!(single_access_token: SecureRandom.hex(20))
     │
     └─ session record persisted to PostgreSQL
         (no custom cached_* attribute cache is written)

2. update_cookie(session:, user:)
     └─ cookies.signed[:session_token] = { value: session.id, httponly: true, expires: 1.day }
     └─ cookies[:is_signed_in] = { value: true, expires: 1.day }
     └─ cookies[:client_cache_version] = { value: cache_version(user:), expires: 1.day }
```

### Destruction (Sign-out)

When a user signs out (via `SessionsController#destroy` — DELETE `/sessions/:id`):

```
1. @session.destroy  (Session record is deleted from PostgreSQL)
     │
     └─ session record deleted from PostgreSQL
         (no custom cached_* attribute cache is evicted)

2. cookies.clear
```

The session is removed from PostgreSQL. Any subsequent request will not find the session and be rejected.

> **Note:** The `sign_out` GET endpoint (`/sign_out`) currently skips `set_current_session` and does not destroy the session record. The `destroy` DELETE endpoint (`DELETE /sessions/:id`) is the reliable sign-out path.

---

## 4. Cross-Instance Invalidation

Session authentication no longer uses `sync_cache`; records are loaded directly from PostgreSQL, so there is no cross-instance cache invalidation for sessions. (Other features may still use `Rails.sync_cache` independently.)

## 5. Component Reference

| Component | File | Responsibility |
|-----------|------|----------------|

| `ApplicationController::AuthenticationConcern` | `app/controllers/concerns/application_controller/authentication_concern.rb` | `set_current_session` with DB lookup, `authenticate` redirect guard, `current_user`, `current_session`. |
| `ApplicationController::CookieConcern` | `app/controllers/concerns/application_controller/cookie_concern.rb` | Sets `session_token` (signed, HTTP-only), `is_signed_in`, and `client_cache_version` cookies. |
| `Companies::Authorizable` | `app/controllers/concerns/companies/authorizable.rb` | Pundit-based authorization on top of authentication. Checks `current_employee.can?(:action, Resource)`. |
| `cache.rb` | `config/initializers/cache.rb` | Defines `Rails.local_cache`, `Rails.sync_cache`, `Rails.global_cache`. |

---

## 6. Error Handling

### Redis Down

| Scenario | Effect |
|----------|--------|
| Redis pub/sub unavailable at write | `publish_invalidation` rescues and logs error. Write still succeeds on local_cache. Other instances may serve stale data until their TTL expires. |
| Redis connection lost (listener) | Background thread rescues, sleeps 5s, retries. Local reads unaffected. Invalidation messages may be missed during the window. |

When Redis is down, **authentication continues to work** because session reads are local SQLite only. This is a safe pattern — no request is incorrectly authenticated or rejected due to Redis unavailability.

### Session Record Deleted Out-of-Band

If a session record is deleted directly (console, rake task, data cleanup), the `after_commit` callback does not fire (no ActiveRecord lifecycle). The sync_cache entry persists with its TTL (1 hour).

The TTL provides the safety net: the stale entry expires after 1 hour at most. Users whose session was manually deleted would also lack the cookie (since the cookie was set at sign-in), so they can't present the session ID.

---

## 7. Backward Compatibility

When sync_cache was introduced, existing session cache entries in `Rails.local_cache` from the old pattern were automatically handled — Solid Cache's TTL naturally expires them within their configured window. No backfill or migration was needed.

---

## 8. Employee account provisioning

An Employee is a company record; only a linked User can sign in. The owner can
create the login while creating the employee or later from the employee's edit page.

| Rule | Behavior |
|---|---|
| Who can provision | Company owner only. Employee create/edit stays permission-based. |
| Password | `User` is created with a random 24-character password. It is never returned, logged, or shown. `users.password_digest` is `NOT NULL`, so a password must exist. |
| Account attributes | `system_role: company_employee`, `verified: true`, `parent_user: company.user`. |
| One owner | A User has at most one `parent_user`. The owner's own User has none. A User cannot work for two owners, and cross-owner sharing is not supported by design. |
| Multiple companies | The same owner may link the same User to one Employee record in each of their own companies. `employees.email` is unique per company, not globally, so the person can appear in each company. |
| Setup link | `UserMailer#invitation_instructions` generates a `:password_reset` token and links to the existing reset form. |
| Expiry | `PASSWORD_RESET_TOKEN_EXPIRY` in `config/initializers/constants.rb` — **15 minutes**, shared with normal password resets. |
| Resend | The owner can resend from the employee edit page. Each send creates a fresh 15-minute link; a successful password change invalidates older links (the token includes the password salt). |
| Existing email | If the User belongs to the same owner (`parent_user_id == company.user_id`), the employee links to it. A User owned by a different owner is refused. An unowned self-signup account (`parent_user_id: nil`) is also refused; it cannot be claimed by an owner here. |
| Duplicate person | A User already linked to another employee in the same company is refused. |
| No login | An Employee with `user_id: nil` cannot sign in on web or mobile. The mobile sign-in error is “No employee profile is linked to this account.” |

The client cache never includes `password_digest` or `single_access_token`
(`ClientCacheController` strips them).

---

## 9. Platform staff allowlists (onboarding checker)

Platform staff access is controlled from code — there is no onboarding UI or
process. Two frozen constants in `config/initializers/constants.rb` list the
only emails that may hold a staff `system_role`:

| Constant | Role it qualifies |
|---|---|
| `SYSTEM_SUPER_ADMIN_EMAILS` | `super_admin` |
| `SYSTEM_ADMIN_EMAILS` | `admin` |

Semantics:

- `User#platform_super_admin?` = `super_admin` role **and** email on the super
  list. `User#platform_staff?` = `platform_super_admin?` **or** (`admin` role
  **and** email on the admin list). The lists never cross: an admin-list email
  with the `super_admin` role (or vice versa) qualifies for nothing.
- Validation: creating or updating a `User` to a staff role with an off-list
  email fails (`Email is not authorized for platform staff access`). Non-staff
  roles are unaffected. The `<code>@system.com` system-company users are list
  entries too (see `docs/SYSTEM_COMPANY.md`).
- **Staff are sign-in only — they never sign up.** A create-only validation
  refuses creating a non-staff `User` whose email is on either list
  (`Email is reserved for platform staff sign-in`), covering web sign-up,
  Google account creation (`User.from_omniauth`), employee-login provisioning,
  and imports. Staff accounts are created by boot provisioning (below);
  provisioned staff then sign in normally (password, Google, mobile admin).
  Pre-existing non-staff rows holding a listed email are grandfathered
  (create-only), so they stay updatable until resolved manually.
- Authentication is unchanged: an off-list staff-role account reaches no
  staff surface — every gate checks the predicates above (`Admin::`,
  `Mobile::Admin::`, `/jobs`, system-employee creation, ticket assignment).
  `User#accessible_companies` and `#permissions` use the same checker, so an
  off-list role grants no cross-company access. At the next server boot the
  provisioning pass also disables the account (see Offboarding).
- The allowlist is server-side only: never logged, and sent to the frontend
  only through `platform_staff?`-gated admin JSON — the System Admins page
  (`Admin::SystemAdminsController`, `/admin/system_admins`) returns the
  reconciled staff emails and statuses so staff can see who is missing,
  conflicted, or not authorized, and resend invitations. Boot logs carry
  user ids, never emails or passwords. Frontend role checks
  are UX redirects; the backend predicates are the truth.

**Onboarding a staff member (automatic at app init):**

1. Add their work email to the matching constant (code change + deploy).
   Emails only — never passwords. Append personal/owner emails at the **end**
   of the super admin list: demo seeding and factories read `.first`.
2. At the next server boot, `Seed::Global::Seeder.ensure_all!` runs
   `Seed::Global::StaffService` (after `SystemService`, inside the boot-seed
   transaction) and creates any missing allowlisted account:
   - **Production:** random password (`SecureRandom.hex(20)`), then a
     `UserMailer#invitation_instructions` email (after commit,
     `deliver_later`) with a signed password-setup link (15-minute expiry;
     forgot-password reissues one). The password is **never** in the mail
     or logs — the link is the only way in. If that mail is lost or expires,
     any platform staff member can resend a fresh link from the System
     Admins page (`POST /admin/system_admins/:id/resend_invitation`, same
     mailer with `company: nil`); only provisioned staff accounts can be
     re-mailed, and `@system.com` system/demo addresses never are.
   - **Dev/test:** the shared `SYSTEM_STAFF_INITIAL_PASSWORD`
     (`"Password@1234"`, in `constants.rb`), no mail — sign in right after init.
   - Existing correct accounts are untouched — boot never resets passwords.
   - An existing account holding the email with a non-staff (or wrong staff)
     role is a **conflict**: logged by user id and left untouched, never
     silently promoted. Resolve manually first (promote, demote, or change
     the account's email), then the next boot reconciles.
3. Manual fallback: `Seed::Global::Seeder.ensure_all!` in a console (boot
   seeding is skipped there) does the same provisioning + reconciliation.

Demo/seed staff (`super_admin_1/2@system.com`, `admin_1/2@system.com`) are
boot-provisioned from the same lists; `Seed::DemoService` then finds them by
email. The `*@system.com` system-company users are created earlier by
`System#ensure_company!`, so provisioning finds them existing — never
duplicated, never mailed.

**Offboarding:** remove the email from the constant (deploy). Staff access
revokes on the next request (the predicates check the list per request), and
at the next server boot `StaffService` disables the account: demoted to
`company_employee` and all sessions revoked. Demoting the `User` manually
first is also fine and keeps the row clean. While the role is staff and the
email is off-list, validation blocks updates to the row until demoted.

**Deploy warning:** any pre-existing staff-role `User` in the database whose
email is not listed is auto-disabled at the first boot after deploy (demoted,
sessions revoked) and loses staff access immediately on deploy. List
production staff emails before deploying.

Personal data: email is basic personal data; the app is Controller for its
own staff accounts; the lists never leave the server (see
`docs/PERSONAL_DATA_PROTECTION.md`).

---

## 10. See Also

- `docs/CACHE.md` — Complete cache documentation (ram_cache, local_cache, sync_cache, global_cache, client cache)
- (Cache::RecordsConcern removed; records are loaded via normal DB queries)
- `docs/ABAC.md` — Permission-based authorization (Pundit on top of auth)
- `config/initializers/cache.rb` — Cache store definitions
- `config/initializers/constants.rb` — `CACHE_DEFAULT_EXPIRY`

---

*End of file*
