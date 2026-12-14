# Skycom → Skyceer — Name Migration

> **Status:** completed in code and verified on 2026-11-29.
> **Scope:** repository-wide rename (code, docs, infrastructure, Android).
> **Data:** intentionally not migrated — development and production data were reset.
> This file is the historical record and the runbook for a fresh machine. It intentionally
> contains the old name so future readers can find the change.

---

## 1. Name

- **Product name:** Skyceer
- **Legal entity:** Skyceer Technologies Inc.
- **Public domain:** `https://skyceer.com`
- **Forbidden:** `Skycom`, `skycom`, `SKYCOM`, `skycom.vn`, `skycom.com`

### Why

We own `skyceer.com`; we do not own `skycom.com`. A product whose name points at a
domain we do not control cannot be branded, marketed, or linked safely, so every
user-facing and code-level reference moved to Skyceer.

### Casing contract

| Context | Value | Example |
|---|---|---|
| Brand, UI copy, prose | `Skyceer` | Skyceer Reception, Welcome to Skyceer! |
| Code, paths, config keys | `skyceer` | `skyceer_development`, `window.SkyceerMobile` |
| Wordmarks, all-caps copy, bank memo | `SKYCEER` | `SKYCEER #{invoice.id}` |
| Domain | `skyceer.com` | `https://skyceer.com` |
| Rails module | `Skyceer` | `Skyceer::Application` |
| Android package | `com.example.skyceerandroid` | placeholder until a store identity is chosen |

---

## 2. Locked decisions

| Decision | Choice |
|---|---|
| Rename scope | Full: Rails module, UI, docs, specs, Docker, database names, storage bucket, Kamal, Android |
| Existing data | Not migrated; the owner resets dev/prod volumes and databases |
| Android app | Never published; `applicationId` renamed |
| Migration record | This file |
| Historical rows | Not backfilled (old notifications, tickets, memos keep their original text) |

---

## 3. Complete mapping

| Area | Old | New |
|---|---|---|
| Rails application module | `Skycom` | `Skyceer` |
| Development database | `skycom_development` | `skyceer_development` |
| Test databases | `skycom_test*` | `skyceer_test*` |
| Production database | `skycom_production` | `skyceer_production` |
| Dev compose project | `skycom_development` | `skyceer_development` |
| Production compose project | `skycom_production` | `skyceer_production` |
| RSpec compose project | `skycom_rspec_test` | `skyceer_rspec_test` |
| Seed-test compose project | `skycom_seed_test` | `skyceer_seed_test` |
| CI compose projects | `skycom-seed-test`, `skycom-rspec-test` | `skyceer-seed-test`, `skyceer-rspec-test` |
| Active Storage bucket | `skycom-<env>` | `skyceer-<env>` |
| Kamal service | `skycom` | `skyceer` |
| Kamal volume | `skycom_storage` | `skyceer_storage` |
| Meilisearch default key | `skycom_master_key_password_2026` | `skyceer_master_key_password_2026` |
| Centrifugo default API key | `skycom_super_secret_api_key_2026` | `skyceer_super_secret_api_key_2026` |
| Centrifugo default HMAC key | `skycom_jwt_hmac_secret_token_key_2026` | `skyceer_jwt_hmac_secret_token_key_2026` |
| Mock gateway headers | `X-Skycom-Bank-Signature`, `X-Skycom-RedirectBank-Signature` | `X-Skyceer-Bank-Signature`, `X-Skyceer-RedirectBank-Signature` |
| Payment transfer memo | `SKYCOM <invoice>` | `SKYCEER <invoice>` |
| Promo notification tag | `Skycom Promotions` | `Skyceer Promotions` |
| System company description | `Skycom platform system company` | `Skyceer platform system company` |
| FAQ slug | `what-is-skycom` | `what-is-skyceer` |
| QR helper default payload | `https://skycom.vn` | `https://skyceer.com` |
| Android package / applicationId | `com.example.skycomandroid` | `com.example.skyceerandroid` |
| Android package directory | `.../com/example/skycomandroid` | `.../com/example/skyceerandroid` |
| Android application class | `SkycomApplication` | `SkyceerApplication` |
| Android bridge class | `SkycomMobileBridge` | `SkyceerMobileBridge` |
| Android fragment | `SkycomWebFragment` | `SkyceerWebFragment` |
| Android JS interface | `window.SkycomMobile` | `window.SkyceerMobile` |
| Android SharedPreferences file | `skycom_mobile` | `skyceer_mobile` |
| Android theme | `Theme.SkycomAndroid` | `Theme.SkyceerAndroid` |
| Android colors | `skycom_green`, `skycom_green_dark` | `skyceer_green`, `skyceer_green_dark` |
| Android Gradle property | `-PskycomBaseUrl` | `-PskyceerBaseUrl` |
| Android root project | `Skycom Android` | `Skyceer Android` |

> `CANONICAL_BASE_URL` and the observability service name already used `skyceer`
> before this migration; they were left unchanged.

---

## 4. What changed

- **188 tracked files, 653 occurrences** (all text; no binary assets).
- Ordered replacement rule, applied in this order so the domain and casing stay correct:
  1. `skycom.vn` / `skycom.com` → `skyceer.com`
  2. `Skycom` → `Skyceer`
  3. `skycom` → `skyceer`
  4. `SKYCOM` → `SKYCEER`
- **Rails:** `module Skyceer`, page titles, PWA manifest, locales, SEO structured data,
  FAQ content and slugs, dictionary keys and Vietnamese translations, support labels,
  validation copy, promo templates and tag, system-company description, payment memo.
- **Infrastructure:** database names, Docker Compose project names and keys, CI `-p`
  names, Kamal service and volume, storage bucket, Meilisearch/Centrifugo defaults,
  webhook signature headers, Dockerfile comments.
- **Android:** package directory and declarations, applicationId/namespace, three class
  files, theme, colors, app label, Gradle property, SharedPreferences, JS bridge, ProGuard
  rule, manifest, README and `HOW_IT_WORKS.md`.
- **Docs:** every file under `docs/`, plus `README.md`, `AGENTS.md`, and `COMMANDS.md`.
- **One targeted correction:** `docs/MOCK_API.md` now points the mock webhook at
  `http://web:3000` instead of `skyceer-web:3000`, because `web` is the Compose service
  DNS name; `skyceer-web` would not resolve.

### Files renamed

```
android/app/src/main/java/com/example/skycomandroid/        → .../skyceerandroid/
android/app/src/test/java/com/example/skycomandroid/        → .../skyceerandroid/
android/app/src/androidTest/java/com/example/skycomandroid/ → .../skyceerandroid/
SkycomApplication.kt   → SkyceerApplication.kt
SkycomMobileBridge.kt  → SkyceerMobileBridge.kt
SkycomWebFragment.kt   → SkyceerWebFragment.kt
```

---

## 5. What was intentionally not changed

- **Git history** — old commits still mention Skycom.
- **Historical database rows** — notifications, tickets, comments, promo tags, and payment
  memos written before the rename keep their original text. No backfill was done.
- **This file** — the migration record must mention the old name.
- **Old Docker volumes, images, and buckets** — they remain on disk until manually pruned;
  the renamed Compose projects create fresh ones.
- **No database migration** — table and column names never contained the brand.

---

## 6. Fresh-start runbook

The old data is intentionally discarded. Run this on a machine that still has `skycom_*`
Docker resources.

### 6.1 Remove the old stack (destructive, optional)

```bash
docker compose -p skycom_development -f docker-compose.yml down -v
docker compose -p skycom_production -f docker-compose.production.yml down -v

# Volumes not declared by the current compose files (for example openobserve)
docker volume ls -q | grep '^skycom_' | xargs -r docker volume rm

# Old images built under the old project names
docker images --format '{{.Repository}}:{{.Tag}}' | grep '^skycom_' | xargs -r docker image rm
```

### 6.2 Start the new infrastructure

```bash
# Infra only; the app runs in the `web` container (`bin/dev` brings everything up)
docker compose up -d postgres redis storage websocket meilisearch mock-api
```

### 6.3 Development database

```bash
docker compose exec web bin/rails db:prepare
```

This creates `skyceer_development`, loads the schema, and seeds a new database.

### 6.4 Test databases

```bash
docker compose exec -e RAILS_ENV=test web bundle exec rake "parallel:create[12]"
docker compose exec -e RAILS_ENV=test web bundle exec rake "parallel:load_schema[12]"
```

Creates `skyceer_test`, `skyceer_test2` … `skyceer_test12`, plus per-worker
`queue_test*` databases. See `docs/PARALLEL_TESTS.md`.

### 6.5 Generated assets

```bash
rm -rf public/assets coverage
bin/rails tmp:clear
```

`public/assets` is ignored by Git but can still serve stale precompiled JavaScript that
contains the old name. Bootsnap's cache is cleared by `tmp:clear`.

### 6.6 Android

```bash
cd android
./gradlew clean :app:testDebugUnitTest :app:assembleDebug
```

Requires a JDK and the SDK path in `android/local.properties`.

---

## 7. Production checklist

The app is not released yet, but a production deployment must still pass these checks.

- [ ] Set `CANONICAL_BASE_URL=https://skyceer.com` (already the default).
- [ ] Create `skyceer_production` in the production Postgres (or let `db:prepare` do it).
- [ ] Ensure the S3/RustFS credentials allow `CreateBucket`, or pre-create
      `skyceer-production`. `config/initializers/storage.rb` creates it at boot when allowed.
- [ ] Deploy with `service: skyceer`; the first deploy creates the `skyceer_storage` volume.
- [ ] Point DNS and TLS at `skyceer.com`; redirect any old `skycom.*` host if it ever existed.
- [ ] Update external OAuth, mailer, and webhook URLs held outside this repository.
- [ ] Rotate the Meilisearch master key and Centrifugo API/HMAC keys; the defaults in
      `config/initializers/constants.rb` are development-only.
- [ ] Keep the Android `applicationId` as `com.example.skyceerandroid` until a real
      reverse-domain package is chosen and signing is set up.
- [ ] Run the verification commands from §8 on the deploy checkout.

---

## 8. Verification

### Acceptance

```bash
git grep -in skycom           # only this file and the AGENTS.md link to it
git ls-files | grep -i skycom # only this file
```

### Boot and schema

```bash
docker compose exec web bin/rails zeitwerk:check
docker compose exec web bin/rails runner 'puts Rails.application.class.name'
# => Skyceer::Application
```

### Tests and quality gates

```bash
docker compose exec web bundle exec parallel_rspec -n 12
bin/rubocop
bin/check_colors --strict
bin/check_env
bin/brakeman
```

### Recorded result (2026-11-29)

| Check | Result |
|---|---|
| `git grep -in skycom` | only this file and the `AGENTS.md` link |
| `docker compose exec web bin/rails zeitwerk:check` | All is good |
| `Rails.application.class.name` | `Skyceer::Application` |
| Session cookie key | `_skyceer_session` |
| `docker compose exec web bundle exec parallel_rspec -n 12` | 6506 examples, 0 failures (8:57) |
| `bin/rubocop` | 2273 files, no offenses |
| `bin/check_colors --strict` | 0 raw colors |
| `bin/check_env` / `bin/check_time` | OK |
| `bundle exec brakeman` | 0 security warnings |

### Manual smoke

1. Open the homepage (EN and VI) — title, logo alt, structured data, footer.
2. Sign in, register, and request a password reset — wordmark and footer.
3. Open the admin layout — “Skyceer Admin”.
4. Open the company FAQ — headings, slugs, and `#faq-what-is-skyceer` anchor.
5. Open POS, Booking, Reception, Inventory, and Store Manager — headers, footers, logos.
6. Open the mobile sign-in page and switch language — `window.SkyceerMobile.reloadTabs()`
   is called by the Android shell; the browser fallback reloads the page.
7. Submit a mock bank webhook with `X-Skyceer-Bank-Signature` — accepted.
8. Confirm a new payment memo starts with `SKYCEER`.
9. Confirm a new signup notification says “Welcome to Skyceer!”.

---

## 9. Rollback

- **Before committing:** `git restore .` returns the working tree to the old names.
- **After committing:** `git revert <sha>` restores the old code. Old `skycom_*` volumes
  and images were not modified by the rename, so a revert plus the old Compose project
  names recovers the previous state.
- **Irreversible:** any data written after the reset into `skyceer_*` databases or the
  `skyceer-*` bucket is not part of the old state.

---

## 10. Out of scope / follow-ups

- `README.md` references `.opencode/plugins/skyceer-context.js`, which does not exist in
  the repository or the local OpenCode config. Create the plugin or remove the sentence.
- The Android package remains a `com.example.*` placeholder; choose a real reverse-domain
  before publishing.
- Historical notifications, tickets, comments, promo tags, and payment memos are not
  backfilled.
- The `stograge` Compose service typo and the `© 2025` footer year are unrelated to this
  rename and were left alone.

---

## 11. Definition of done

- [x] Zero tracked `skycom` occurrences outside this file and its `AGENTS.md` link.
- [x] Rails module is `Skyceer`.
- [x] Database, Compose, bucket, and Kamal names moved to `skyceer`.
- [x] Android package, classes, theme, label, and bridge moved to `skyceer`.
- [x] All docs, README, AGENTS, and COMMANDS updated.
- [x] Migration record written (this file).
- [x] Full test suite green (6506 examples, 0 failures).
- [x] RuboCop, color, environment, and Brakeman gates green.
- [ ] Manual smoke sign-off.
