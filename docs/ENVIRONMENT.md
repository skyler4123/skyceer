# Environment & Credentials Convention

Every environment-backed value in the app has **one declaration** and **one precedence rule**.

## 1. The rule

```text
ENV["VARIABLE"].presence  >  Rails.application.credentials.dig(:variable)  >  hardcoded default
```

1. **ENV** — checked first so any environment can be overridden from the shell, a container,
   Kamal, or CI without re-encrypting credentials.
2. **Credentials** — the durable secret store (`bin/rails credentials:edit`).
3. **Default** — keeps development and test bootable with zero setup.

A blank ENV value counts as unset, so `MEILISEARCH_HOST=` falls through to credentials/default.
Never put the same value in two places.

### 1.1 Local mode (`IS_LOCAL`)

`IS_LOCAL` is the bootstrap switch for the whole panel. It is read from ENV only —
never credentials — so a shared credential file can never pin production to defaults.
Accepted values are `1`, `t`, and `true` (case-insensitive); anything else is `false`.

| `IS_LOCAL` | Resolution |
|---|---|
| unset / `false` | ENV → credentials → hardcoded default (the rule above) |
| `true` | hardcoded default only; ENV and credentials are both ignored |

**Exceptions:** `GEMINI_API_KEY` and `GOOGLE_CLIENT_ID` / `GOOGLE_CLIENT_SECRET`
use their credentials as compiled-in defaults, so `IS_LOCAL=true` reads the
credential instead of pinning the value to `nil` (see §2). ENV is still
ignored in local mode.

Use it per process when a machine has stray shell variables: `IS_LOCAL=true bin/dev`.
Do not export it globally — it pins env-backed constants to their defaults
(the credential-default exceptions above still read credentials). `TEST_ENV_NUMBER`
is exempt: it always reads ENV, so parallel workers keep their own Redis DB, Meilisearch
index, and retry state. Booting production with `IS_LOCAL=true` raises during initialization.

On a local host, run tests as `IS_LOCAL=true bundle exec parallel_rspec -n 14 [paths]`
so Postgres resolves to `localhost` instead of the Docker service name in the test
credentials. See `docs/PARALLEL_TESTS.md`.

### 1.2 Development host is `localhost`

Every development service — Postgres, Redis, Meilisearch, Centrifugo, MinIO/RustFS, the
mock API — is addressed as `localhost` from Rails, the browser, and the test runner.
Never put a container IP in dev credentials or ENV: it is machine-specific, breaks on the
next machine, and contradicts every developer doc.

That only holds when the dev box shares the host network namespace. A Distrobox created
with `--unshare-all` or `--unshare-netns` gets its own namespace, and the host can then
reach Rails only through the container IP. Create it without those flags — see
`docs/IMMUTABLE_OS_SETUP.md` §2.2 and §0.1.

The one exception is a **container calling back to Rails**: the mock API runs in Docker,
so its webhook target is `http://host.docker.internal:3000` (mapped by `extra_hosts` in
`docker-compose.yml`). `localhost` there would mean the mock container itself. The mock's
browser-facing hosted-checkout URL stays on `localhost:4000` (`docs/MOCK_API.md`).

## 2. Where declarations live

All ENV reads happen in `config/initializers/constants.rb`, in the
`Environment-backed configuration` section. Every other Ruby file — initializer, service, model,
controller, job, seed, spec — uses the constant.

```ruby
# config/initializers/constants.rb
MEILISEARCH_HOST = resolve_env.("MEILISEARCH_HOST", "http://localhost:7700")
```

`resolve_env` is the single implementation of the two-mode rule. Each declaration
passes the ENV name and the hardcoded default once.

- **Constant name = ENV name.** `MEILISEARCH_HOST` ↔ `ENV["MEILISEARCH_HOST"]`.
  Grep either way and you land on the same concept.
- **Credential key is derived.** `MEILISEARCH_HOST` → `:meilisearch_host` (the ENV
  name downcased). The encrypted file already uses this shape, so no mapping table exists.
- **One exception:** `AWS_ENDPOINT_URL` passes the legacy credential key explicitly:

```ruby
AWS_ENDPOINT_URL = resolve_env.("AWS_ENDPOINT_URL", "http://localhost:9000", :aws_endpoint)
```

- **Two secrets default to their credential:** `GEMINI_API_KEY` and
  `GOOGLE_CLIENT_ID` / `GOOGLE_CLIENT_SECRET` pass the credential as the default
  so the value survives `IS_LOCAL=true`. Without it, local mode would pin the key
  to `nil` and the AI status page would report "not configured" on a machine that
  already has it; for Google it would also make real sign-in impossible under
  `bin/dev` (development no longer uses the OmniAuth mock — see `omniauth.rb`):

```ruby
GEMINI_API_KEY = resolve_env.("GEMINI_API_KEY", Rails.application.credentials.dig(:gemini_api_key))
GOOGLE_CLIENT_ID = resolve_env.("GOOGLE_CLIENT_ID", Rails.application.credentials.dig(:google_client_id))
```

  ENV still wins when `IS_LOCAL` is not set, and a missing credential stays `nil`
  ("not configured"). Do not copy this shape to other secrets without the same
  reasoning: for Google it is safe because each environment's credentials file
  holds only that environment's OAuth client (dev client locally, prod client in
  production), so local mode never exposes the production secret.

- Typed values coerce at declaration:

```ruby
JOB_CONCURRENCY = resolve_env.("JOB_CONCURRENCY", 1).to_i

TEST_RUN_INSIDE_DOCKER = ActiveModel::Type::Boolean.new.cast(
  resolve_env.("TEST_RUN_INSIDE_DOCKER", false)
)
```

`ActiveModel::Type::Boolean` treats `"false"`, `"0"`, `"no"`, `"off"` as false — use it for flags.

### Consumers

```ruby
# config/initializers/meilisearch.rb
Meilisearch::Rails.configuration = {
  meilisearch_url: MEILISEARCH_HOST,
  meilisearch_api_key: MEILISEARCH_API_KEY,
  per_environment: true
}

# app/services/payments/mock_qr_gateway.rb
conn = Faraday.new(url: MOCK_QR_GATEWAY_URL)

# config/queue.yml
processes: <%= JOB_CONCURRENCY %>

# config/redis/shared.yml
development:
  url: <%= REDIS_URL_DEVELOPMENT %>
```

## 3. Catalog

### 3.1 Declared in `config/initializers/constants.rb`

| ENV | Constant | Credential key | Default | Read by |
|---|---|---|---|---|
| `IS_LOCAL` | `IS_LOCAL` | — (bootstrap, ENV only) | `false` | `constants.rb` itself |
| `CANONICAL_BASE_URL` | `CANONICAL_BASE_URL` | `canonical_base_url` | `https://skyceer.com` | `app/helpers/home_helper.rb`, homepage SEO |
| `MEILISEARCH_HOST` | `MEILISEARCH_HOST` | `meilisearch_host` | `http://localhost:7700` | `meilisearch.rb` |
| `MEILISEARCH_API_KEY` | `MEILISEARCH_API_KEY` | `meilisearch_api_key` | `skyceer_master_key_password_2026` | `meilisearch.rb` |
| `CENTRIFUGO_API_KEY` | `CENTRIFUGO_API_KEY` | `centrifugo_api_key` | `skyceer_super_secret_api_key_2026` | `websocket.rb` |
| `CENTRIFUGO_ENDPOINT` | `CENTRIFUGO_ENDPOINT` | `centrifugo_endpoint` | `http://localhost:8000/api` | `websocket.rb` |
| `CENTRIFUGO_WS_URL` | `CENTRIFUGO_WS_URL` | `centrifugo_ws_url` | `ws://localhost:8000/connection/websocket` | `application/admin/mobile` layouts |
| `CENTRIFUGO_TOKEN_HMAC_SECRET_KEY` | `CENTRIFUGO_TOKEN_HMAC_SECRET_KEY` | `centrifugo_token_hmac_secret_key` | `skyceer_jwt_hmac_secret_token_key_2026` | `websocket.rb` |
| `GOOGLE_CLIENT_ID` | `GOOGLE_CLIENT_ID` | `google_client_id` | credential `google_client_id` (nil when absent) | `omniauth.rb` |
| `GOOGLE_CLIENT_SECRET` | `GOOGLE_CLIENT_SECRET` | `google_client_secret` | credential `google_client_secret` (nil when absent) | `omniauth.rb` |
| `GEMINI_API_KEY` | `GEMINI_API_KEY` | `gemini_api_key` | credential `gemini_api_key` (nil when absent) | `Ai::Chat::Config`, Go `ai_stream` |
| `AI_STREAM_URL` | `AI_STREAM_URL` | `ai_stream_url` | `http://localhost:4100/api/v1/chat/stream` | `Companies::ChatsController`, `docs/AI_CHAT.md` |
| `AI_STREAM_INTERNAL_URL` | `AI_STREAM_INTERNAL_URL` | `ai_stream_internal_url` | `http://localhost:4100` | `Ai::StreamerClient`, `docs/AI_CHAT.md` |
| `AI_STREAM_TOKEN_SECRET` | `AI_STREAM_TOKEN_SECRET` | `ai_stream_token_secret` | `local_ai_stream_token_secret_2026` | `Ai::Chat::Token`, `Internal::Ai::RuntimeConfigsController`, Go `ai_stream` |
| `AI_INTERNAL_SECRET` | `AI_INTERNAL_SECRET` | `ai_internal_secret` | `local_ai_internal_secret_2026` | `Internal::Ai::ChatAuthorizationsController`, `Ai::StreamerClient`, Go `ai_stream` |
| `GEMINI_API_BASE_URL` | `GEMINI_API_BASE_URL` | `gemini_api_base_url` | `https://generativelanguage.googleapis.com/v1beta` | `Ai::Chat::Config`, Go `ai_stream` |
| `MOCK_QR_GATEWAY_URL` | `MOCK_QR_GATEWAY_URL` | `mock_qr_gateway_url` | `http://localhost:4000/api/v1/bank/qr-generate` | `mock_qr_gateway.rb` |
| `MOCK_QR_WEBHOOK_URL` | `MOCK_QR_WEBHOOK_URL` | `mock_qr_webhook_url` | `http://host.docker.internal:3000/webhooks/payments/mock_qr_gateway` | `mock_qr_gateway.rb` |
| `MOCK_REDIRECT_GATEWAY_URL` | `MOCK_REDIRECT_GATEWAY_URL` | `mock_redirect_gateway_url` | `http://localhost:4000/api/v1/bank/redirect-session` | `mock_redirect_gateway.rb` |
| `MOCK_REDIRECT_WEBHOOK_URL` | `MOCK_REDIRECT_WEBHOOK_URL` | `mock_redirect_webhook_url` | `http://host.docker.internal:3000/webhooks/payments/mock_redirect_gateway` | `mock_redirect_gateway.rb` |
| `MOCK_API_PING_URL` | `MOCK_API_PING_URL` | `mock_api_ping_url` | `http://localhost:4000/api/v1/ping` | `spec/system/mock_api_connection_spec.rb` |
| `WEBHOOK_BANK_PAYMENT_SECRET` | `WEBHOOK_BANK_PAYMENT_SECRET` | `webhook_bank_payment_secret` | `local_secure_dev_secret` | `Webhooks::Payments::*Controller` |
| `WEBHOOK_REDIRECT_PAYMENT_SECRET` | `WEBHOOK_REDIRECT_PAYMENT_SECRET` | `webhook_redirect_payment_secret` | `local_secure_dev_secret` | `Webhooks::Payments::*Controller` |
| `JOB_CONCURRENCY` | `JOB_CONCURRENCY` | `job_concurrency` | `1` | `config/queue.yml` |
| `REDIS_URL_PRODUCTION` | `REDIS_URL_PRODUCTION` | `redis_url_production` | `redis://127.0.0.1:6379/0` | `config/redis/shared.yml` |
| `REDIS_URL_DEVELOPMENT` | `REDIS_URL_DEVELOPMENT` | `redis_url_development` | `redis://127.0.0.1:6379/0` | `config/redis/shared.yml` |
| `REDIS_URL_TEST` | `REDIS_URL_TEST` | `redis_url_test` | `redis://127.0.0.1:6379/0` | `config/redis/shared.yml` |
| `AWS_ACCESS_KEY_ID` | `AWS_ACCESS_KEY_ID` | `aws_access_key_id` | `admin` | `config/storage.yml` |
| `AWS_SECRET_ACCESS_KEY` | `AWS_SECRET_ACCESS_KEY` | `aws_secret_access_key` | `password` | `config/storage.yml` |
| `AWS_ENDPOINT_URL` | `AWS_ENDPOINT_URL` | `aws_endpoint` | `http://localhost:9000` | `config/storage.yml` |
| `MISSION_CONTROL_USER` | `MISSION_CONTROL_USER` | `mission_control_user` | `dev` | `mission_control.rb` |
| `MISSION_CONTROL_PASSWORD` | `MISSION_CONTROL_PASSWORD` | `mission_control_password` | `secret` | `mission_control.rb` |
| `TEST_ENV_NUMBER` | `TEST_ENV_NUMBER` | `test_env_number` | `""` | `meilisearch.rb`, `config/redis/shared.yml`, `spec/retry_helper.rb`; always ENV-based, `IS_LOCAL` exempt |
| `TEST_RUN_INSIDE_DOCKER` | `TEST_RUN_INSIDE_DOCKER` | `test_run_inside_docker` | `false` | `spec/selenium_helper.rb` |
| `SKIP_DB_SEED` | `SKIP_DB_SEED` | `skip_db_seed` | `false` | `db/seeds.rb` |

`ASSUME_SSL` is not env-backed: it is hardcoded `true` in `constants.rb` (a plain
deployment constant that drives `assume_ssl` + `force_ssl` in `config/initializers/ssl.rb`).

`SKIP_DB_SEED=true` skips the seed that `db:prepare` runs on a freshly created
database. The rspec container sets it; the seed-test pipeline leaves it unset so
seeding is exercised.

### 3.2 Inline-only (documented exceptions)

These files are evaluated before `config/initializers/constants.rb`, outside the initializer
sequence, or by a gem that owns the variable. They repeat the same `ENV → credentials → default`
rule inline; do not add new ones without a comment and a `bin/check_env` allowlist entry.
`IS_LOCAL` reaches only the eight `POSTGRES_*` values below, read inline in `database.yml`;
the other inline exceptions ignore it.

| ENV | File | Rule |
|---|---|---|
| `POSTGRES_USER` | `config/database.yml` | ENV → `postgres_user` → `postgres`, or `postgres` when `IS_LOCAL` |
| `POSTGRES_PASSWORD` | `config/database.yml` | ENV → `postgres_password` → `password`, or `password` when `IS_LOCAL` |
| `POSTGRES_HOST` | `config/database.yml` | ENV → `postgres_host` → `localhost`, or `localhost` when `IS_LOCAL` |
| `POSTGRES_PORT` | `config/database.yml` | ENV → `postgres_port` → `5432`, or `5432` when `IS_LOCAL` |
| `POSTGRES_QUEUE_USER` | `config/database.yml` | ENV → `postgres_queue_user` → `postgres_queue`, or `postgres_queue` when `IS_LOCAL` |
| `POSTGRES_QUEUE_PASSWORD` | `config/database.yml` | ENV → `postgres_queue_password` → `password`, or `password` when `IS_LOCAL` |
| `POSTGRES_QUEUE_HOST` | `config/database.yml` | ENV → `postgres_queue_host` → `localhost`, or `localhost` when `IS_LOCAL` |
| `POSTGRES_QUEUE_PORT` | `config/database.yml` | ENV → `postgres_queue_port` → `5432`, or `5433` when `IS_LOCAL` |
| `RAILS_MAX_THREADS` | `config/database.yml` (pool) | ENV → `5` |
| `TEST_ENV_NUMBER` | `config/database.yml` (test DB suffix) | ENV only |
| `RAILS_LOG_LEVEL` | `config/environments/production.rb` | ENV → `info` |
| `RAILS_LOG_TO_STDOUT` | `config/environments/development.rb` | ENV only |
| `CI` | `config/environments/test.rb` | ENV only |
| `RAILS_MAX_THREADS` | `config/puma.rb` | ENV → `3` |
| `PORT` | `config/puma.rb` | ENV → `3000` |
| `PIDFILE` | `config/puma.rb` | ENV only |
| `SOLID_QUEUE_IN_PUMA` | `config/puma.rb` | ENV only |
| `BUNDLE_GEMFILE` | `config/boot.rb`, `bin/kamal` | framework |
| `RAILS_ENV` | `spec/rails_helper.rb` | spec bootstrap |

Framework/gem-owned variables are configured with their standard names and are not redeclared:
`RAILS_MASTER_KEY`, `SECRET_KEY_BASE`, `SECRET_KEY_BASE_DUMMY`, `DATABASE_URL` (Rails merges it over
`database.yml`), and `SOLID_CACHE_CONFIG`.

### 3.3 Out of scope

- `mock_api/main.go` — Go dev server with its own port; reads `MOCK_PUBLIC_BASE_URL`
  and `MOCK_RAILS_BASE_URL` from its container environment (`docs/MOCK_API.md`).
- `android/` — `BuildConfig.BASE_URL` comes from the Gradle property `-PskyceerBaseUrl`.
- `docker-compose*.yml`, `Dockerfile`, `Procfile.dev`, `config/deploy.yml`, `.kamal/secrets`,
  `.github/workflows/*` — these **set** ENV for containers/jobs; they are not readers.

### 3.4 Removed integrations

Lograge and OpenTelemetry are not installed. `docs/OBSERVABILITY.md` holds the
verbatim restore recipe (gems, initializer, middleware, constants, compose service).

## 4. Production warning

`constants.rb` warns once at boot in production when a secret with a compiled-in dev default is
unset. It checks ENV and credentials only:

```text
[env] MEILISEARCH_API_KEY is unset; using its compiled-in development default.
```

Secrets covered: `MEILISEARCH_API_KEY`, `CENTRIFUGO_API_KEY`, `CENTRIFUGO_TOKEN_HMAC_SECRET_KEY`,
`WEBHOOK_BANK_PAYMENT_SECRET`, `WEBHOOK_REDIRECT_PAYMENT_SECRET`, `AWS_SECRET_ACCESS_KEY`,
`MISSION_CONTROL_PASSWORD`.

`GEMINI_API_KEY` and `GOOGLE_CLIENT_ID` / `GOOGLE_CLIENT_SECRET` are
deliberately absent: their defaults are their credentials, which may
themselves be missing, so an unset key is a valid "not configured" state. The
chat page and the admin AI Providers card report the Gemini key, and Google
sign-in fails at Google's window, instead of warning at boot.

The Postgres password lives in `database.yml` (inline exception) and is not covered — set
`DATABASE_URL` or `POSTGRES_PASSWORD` in production.

`ASSUME_SSL` is hardcoded `true` (see the note after the catalog in §3.1), so there is no
env switch that weakens HTTPS enforcement in production; exercise the production compose
stack locally over Traefik HTTPS (`https://localhost`) instead of plain HTTP.

`IS_LOCAL=true` in production raises during initialization instead of warning: pinning every
env-backed constant to its development default is never a valid production state.

## 5. Load order

`config/initializers/*.rb` load alphabetically. `constants.rb` loads after `assets.rb` and
`cache.rb`; those two must not read env constants. All other initializers (`meilisearch.rb`,
`omniauth.rb`, `websocket.rb`, `mission_control.rb`) load after it.

Lazily parsed YAML (`config/storage.yml`, `config/redis/shared.yml`, `config/queue.yml`) is read
after initialization, so it resolves the constants. `config/database.yml` is deliberately inline.

## 6. Adding a new environment variable

1. Declare it in the `Environment-backed configuration` section of
   `config/initializers/constants.rb`:

   ```ruby
   NEW_THING_URL = resolve_env.("NEW_THING_URL", "http://localhost:1234")
   ```

2. Use the constant everywhere. No `ENV` reads in app code.
3. If it can only be read from an early/lazy file, add it to the inline table in §3.2 and to the
   `bin/check_env` allowlist with a comment.
4. If it is a secret with a dev default, add it to the production warning hash.
5. Add it to the catalog table above.
6. Run `bin/check_env`, `bin/rubocop`, and `IS_LOCAL=true bundle exec parallel_rspec -n 14 spec/initializers/environment_configuration_spec.rb`.

`IS_LOCAL` needs no per-variable work: the resolver applies it to every declaration
automatically.

## 7. Verification

```bash
bin/check_env
IS_LOCAL=true bundle exec parallel_rspec -n 14 spec/initializers/environment_configuration_spec.rb
```

The spec boots Rails in a subprocess and proves ENV precedence, default fallback, the
`IS_LOCAL` modes and production refusal, Postgres local pinning, integer and boolean coercion,
catalog completeness, and that the guard passes.

Manual smoke:

```bash
bin/rails runner 'puts MEILISEARCH_HOST'                                  # default
MEILISEARCH_HOST=http://env.test bin/rails runner 'puts MEILISEARCH_HOST' # ENV wins
IS_LOCAL=true MEILISEARCH_HOST=http://env.test bin/rails runner 'puts MEILISEARCH_HOST' # default
bin/rails runner 'p Rails.application.config_for("redis/shared")'         # YAML constant
ActiveStorage::Blob.service.class                                         # S3 from storage.yml
```

## 8. File reference

| File | Role |
|---|---|
| `config/initializers/constants.rb` | The one declaration panel |
| `config/initializers/meilisearch.rb` | Consumes Meilisearch constants |
| `config/initializers/websocket.rb` | Consumes Centrifugo constants |
| `config/initializers/omniauth.rb` | Consumes Google OAuth constants |
| `config/initializers/mission_control.rb` | Consumes Mission Control constants |
| `app/services/payments/mock_qr_gateway.rb` | Consumes mock QR URLs |
| `app/services/payments/mock_redirect_gateway.rb` | Consumes mock redirect URLs |
| `app/services/ai/gemini_service.rb` | Consumes Gemini key + base URL |
| `config/storage.yml` | S3/RustFS from constants |
| `config/redis/shared.yml` | Redis URLs from constants |
| `config/queue.yml` | Solid Queue concurrency from the constant |
| `config/database.yml` | Inline Postgres ENV precedence |
| `bin/check_env` | Guard: raw ENV reads outside the allowlist fail |
| `spec/initializers/environment_configuration_spec.rb` | Precedence + catalog proof |
