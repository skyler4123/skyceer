# Constants Convention

## Rule
All app-wide constant values **MUST** be defined in `config/initializers/constants.rb`.
Never hardcode values inline in models, controllers, jobs, services, or concerns.

**Centralize by default**: even a constant read by exactly **one** file belongs in
`config/initializers/constants.rb` — one place to find, compare, and tune every knob
(durations, limits, schedules, magic strings). A constant stays at its usage site only
when it is genuinely file-private (an internal key or tag with no operational meaning),
and it should be promoted the next time that file is touched. Several existing
single-file constants (e.g. `COOKIE_EXPIRY`, `OWNER_POLICY_RESOURCE`) are grandfathered
under that clause.

## Why
- **Single source of truth** — change one place, not 7+
- **Eliminates duplication** — image limits, owner strings, cache TTLs were duplicated across up to 9 files
- **Inline hardcoding is prohibited**

## Environment-backed constants

Values that can come from the environment follow one extra rule:

```text
ENV["VARIABLE"].presence  >  Rails.application.credentials.dig(:variable)  >  hardcoded default
```

`IS_LOCAL=true` pins every env-backed constant to its hardcoded default and ignores ENV and
credentials; the default is `false`. It accepts `1`/`t`/`true` (any case), is read from ENV only,
refuses to boot in production, and is honored inline for the Postgres connection values in
`config/database.yml`. `TEST_ENV_NUMBER` is exempt: it always reads ENV so parallel workers stay
isolated.

They are declared once in `config/initializers/constants.rb` (constant name = ENV name) and every
other file uses the constant. The full catalog, pre-boot exceptions, and the production warning
live in `docs/ENVIRONMENT.md`. Env-backed constants always live in
`config/initializers/constants.rb`; the file-private exception described above **does not apply** to them.

## System name (BE↔FE mirror)

The product name has exactly two homes, and they mirror each other 1:1:

| Side | Home |
|---|---|
| BE | `SYSTEM_NAME` in `config/initializers/constants.rb` |
| FE | `SYSTEM_NAME` in `app/javascript/controllers/helpers/system_helpers.js` |

- **Keep in sync:** change both in the same commit, or the UI and the server disagree on the
  product name. `spec/models/system_name_spec.rb` fails if the FE literal drifts from the BE one.
- **Derived casings, never a second literal:** `SYSTEM_NAME_UPCASE` is derived
  (`SYSTEM_NAME.upcase` BE / `SYSTEM_NAME.toUpperCase()` FE). Lowercase is `SYSTEM_NAME.downcase`
  at the call site. Never store `"SKYCEER"`/`"SYSTEM"` as a separate string.
- **Use the constant only where the name itself is the content:** wordmarks, page titles
  (`"Sign in · #{SYSTEM_NAME}"`), PWA manifest, SEO/structured data, locale entries
  (`%{system_name}` in `config/locales/home.*.yml`), the payment-memo prefix
  (`SYSTEM_NAME_UPCASE`), `X-System-*` webhook headers, and computed dictionary keys
  (``[`${SYSTEM_NAME} POS`]`` — keep them single-line; `bin/build_chatbot_labels` resolves them).
- **In sentences, drop the word entirely** — do not substitute any casing:
  "Delete your account", "platform staff", "contact support", "What will be deleted".
  Never write a new brand literal (`Skyceer` / `SKYCEER` / `skyceer`) in app code or docs prose.
- **Identifiers use the generic `SYSTEM_` prefix** (`SYSTEM_SUPER_ADMIN_EMAILS`,
  `SYSTEM_ADMIN_EMAILS`, `SYSTEM_STAFF_INITIAL_PASSWORD`) so a future rebrand changes the
  two `SYSTEM_NAME` values only — never code identifiers.

**Structural exceptions** (identity, not copy — renaming them is a fresh-start migration,
see `docs/MIGRATION_SKYCOM_TO_SKYCEER.md`): database/Compose/bucket/Kamal names
(`skyceer_*`, `skyceer-<env>`), the `skyceer.com` domain and `CANONICAL_BASE_URL` default,
default secret strings, the Rails module `Skyceer::Application` (and its session cookie),
the Android package/bridge (`com.example.skyceerandroid`, `window.SkyceerMobile`), the Go
module `skyceer/ai_stream`, the `X-Skyceer-*` legacy names in that migration record, and
the local checkout path (`~/Documents/skyceer`).

## What Belongs Here

| Type | Examples |
|------|----------|
| Numeric limits/thresholds | `MAX_IMAGE_ATTACHMENTS`, `COMPANY_PROCESSING_BATCH_SIZE` |
| Time durations | `COOKIE_EXPIRY`, `CACHE_DEFAULT_EXPIRY` |
| Job schedule knobs | `WELCOME_NOTIFICATION_DELAY` — onboarding delay before `Companies::WelcomeNotificationJob` runs |
| Magic strings | `OWNER_BUSINESS_TYPE`, `OWNER_POLICY_RESOURCE` |
| System name | `SYSTEM_NAME` / `SYSTEM_NAME_UPCASE` — BE↔FE mirror, see "System name" above |
| File/upload constraints | `MAX_IMAGE_FILE_SIZE`, `ACCEPTABLE_IMAGE_TYPES` |
| Image variant dimensions | `IMAGE_FULL_DIMENSIONS`, `AVATAR_PROFILE_DIMENSIONS` |
| Cache TTLs | `CACHE_DEFAULT_EXPIRY` (in `config/initializers/constants.rb`) |
| Billing defaults & pricing | `DEFAULT_FREE_TIER_ALLOWANCES`, `US_PRICES` / `VN_PRICES` / `PRICES_BY_COUNTRY` (in `app/models/billing_resource.rb`) |
| Array configs | `ALLOWED_TABLE_ALIGNS`, `PROPERTY_MAPPING_SUPPORTED_KEYS` |
| Staff email allowlists | `SYSTEM_SUPER_ADMIN_EMAILS` / `SYSTEM_ADMIN_EMAILS` — the only emails allowed to hold the `super_admin`/`admin` roles; boot-provisioned sign-in-only accounts (emails only, never passwords; see `docs/AUTHENTICATION.md` §9). `SYSTEM_STAFF_INITIAL_PASSWORD` is the dev/test initial password for provisioned staff and demo seed users |
| Enum mappings | `TIMEZONES`, `CURRENCIE_CODES`, `LIFECYCLE_STATUS`, `WORKFLOW_STATUS`, `COMPANY_WORKFLOW_STATUS` |
| Credit purchase tiers | `CREDIT_RATES` — per-country `{ money_cents => credits }` map |
| Company subscription plans | `COMPANY_SUBSCRIPTION_PLANS` — per-country/term plan snapshots (`base_money_amount_cents`, `base_credit_amount`, `duration_days`, `discount_basis_points`, `enabled`); `COMPANY_SUBSCRIPTION_BONUS_BASIS_POINTS` is the +20% default |
| Resource Usage prices | `RESOURCE_USAGE_RATES` — global flat credit cost per record creation, by resource type (not country-based); settlement cadence in `RESOURCE_USAGE_SETTLEMENT_*` |
| Signup credit grant | `SIGNUP_PROMO_CREDITS` — promo credits granted to every new company, including system-owned companies |
| Environment-backed config | `MEILISEARCH_HOST`, `AWS_ACCESS_KEY_ID` — see `docs/ENVIRONMENT.md` |

## What Stays Local

| Scope | Reason |
|-------|--------|
| File-private values | Genuinely internal to one file (e.g. storage keys, internal tag strings). Operational knobs still go to `constants.rb` |
| Environment-specific infrastructure config (`database.yml`, `cache.yml`, `queue.yml`) | Per-environment, not app-wide. `database.yml` repeats the ENV > credentials > default rule inline; see `docs/ENVIRONMENT.md` |
| Migration/schema defaults | Historical snapshots, not runtime config |
| Seed/fixture data (brand names, facility names, test counts) | Test/fixture data, not configuration |
| Test configuration (`spec/retry_helper.rb`) | Testing scope only |
| Gem-specific settings in their own initializers | Belongs with the gem config |

## How to Add a New Constant

1. Open `config/initializers/constants.rb`
2. Add the constant in the appropriate section with a descriptive comment
3. Freeze arrays and hashes with `.freeze`
4. Replace all inline usages with the constant name
5. Run `bin/rubocop` to verify

> Add the constant to `config/initializers/constants.rb` even if only one file
> reads it today — centralizing keeps every knob discoverable. Only a genuinely
> file-private value (an internal key/string with no operational meaning) may live
> at its usage site, and it gets promoted when that file is next touched.

## Examples

```ruby
# Good — centralized, even though only one file reads it
MAX_IMAGE_ATTACHMENTS = 3
WELCOME_NOTIFICATION_DELAY = 1.minute

# Acceptable — genuinely file-private (grandfathered; promote on touch)
OWNER_POLICY_RESOURCE = "all"

# Bad — hardcoded inline (DO NOT DO THIS)
if image_attachments.length > 3
```

## Referencing in Code

Constants are available globally in all Ruby files — no require or import needed:

```ruby
# In models
validates :phone_number, length: { maximum: MAX_PHONE_NUMBER_LENGTH }

# In controllers
cookies.signed[:session_token] = { value: session.id, expires: COOKIE_EXPIRY }

# In jobs
Company.find_each(batch_size: COMPANY_PROCESSING_BATCH_SIZE)

# In services
CORE_FREE_FEATURES.each do |feature_name|
  ContractFeature.find_or_create_by!(name: feature_name)
end
```
