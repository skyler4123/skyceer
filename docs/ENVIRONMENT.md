# Environment & Credentials Convention

Every environment-backed value in the app has **one declaration** and **one precedence rule**.

## 1. The rule

```text
ENV["VARIABLE"].presence  >  Rails.application.credentials.dig(:variable)  >  hardcoded default
```

1. **ENV** — checked first so any environment can be overridden from the shell, a container,
   or CI without re-encrypting credentials.
2. **Credentials** — the durable secret store (`bin/rails credentials:edit`).
3. **Default** — keeps development and test bootable with zero setup.

A blank ENV value counts as unset, so `MEILISEARCH_HOST=` falls through to credentials/default.
Never put the same value in two places.

### 1.1 Where topology lives

There is exactly one resolution rule (§1) in every environment — dev
containers, test containers, production, CI. **Topology** (hosts/ports/URLs)
lives in each environment's credentials file, which is Docker-shaped in
dev/test: `postgres`, `postgres-queue`, `redis`, `meilisearch`, `websocket`,
`storage`, `mock-api`, `ai-stream`, `web`. Compose files add only
deployment-shape env (e.g. `RAILS_ENV`, `SMTP_ADDRESS` via the
`smtp_address` credential). Browser-facing credential values stay on
`localhost` (published ports): `centrifugo_ws_url`, `ai_stream_url`.
Presigned storage URLs instead use the per-service
`public_endpoint_url` attribute in `config/storage.yml` (§1.2), not a
credential.

Consequences:

- Rails only runs inside Docker (dev `web`, test runner). Host-run
  `bin/rails server/console/runner` is retired — service names do not
  resolve on the host. Host tools that never boot Rails (`bin/rubocop`,
  `bin/brakeman`, `bin/check_*`) still run on the host.
- Run tests only via `bin/parallel_rspec` (parallel by default;
  single-process via `bin/rspec`; see `docs/PARALLEL_TESTS.md`) —
  never `parallel_rspec`/`rspec` on the host.
- `TEST_ENV_NUMBER` is an ordinary declaration: `parallel_rspec` sets it
  per worker so Redis DBs, Meilisearch indexes, and retry state stay
  isolated.

### 1.2 Addressing by caller

- **Container → container:** service names (`redis://redis:6379/0`,
  `http://meilisearch:7700`, `http://storage:9000`, …). Never a container
  IP, never `localhost` (that is the calling container itself).
- **Browser (on the host) → app/services:** `localhost` published ports —
  Rails `3000`, Centrifugo ws `8000`, ai-stream `4100`, storage `9000`,
  mock hosted checkout `4000`, Mailpit UI `8025`.
- **Container → Rails callbacks:** `http://web:3000/...` in dev/test
  credentials (mock webhooks, ai-stream `RAILS_INTERNAL_URL`); the
  `host.docker.internal:3000` fallback (compose `extra_hosts`) reaches the
  published host port and is still allowlisted in `development.rb`.
- **Presigned S3 URLs:** server-side operations (upload/download/delete)
  use the internal `endpoint` declared by the service in
  `config/storage.yml` (dev/test credentials point
  `RUSTFS_LOCAL_ENDPOINT_URL` at the `storage` service, resolved by
  Docker DNS). Presigned URLs handed to the browser — blob redirects,
  variant URLs, direct-upload URLs — are signed with that service's
  optional `public_endpoint_url` attribute by the
  `Storage::S3PublicEndpoint` prepend
  (`app/services/storage/s3_public_endpoint.rb`, wired in
  `config/initializers/storage_public_endpoint.rb`), because SigV4
  signatures cover the host: rewriting a signed URL's host would break
  the signature. For `rustfs_local` the attribute's value is the
  `RUSTFS_LOCAL_PUBLIC_ENDPOINT_URL` constant, which has no coded
  default: each environment's credentials set it (`http://localhost:9000`
  in development, `http://storage:9000` in test, the production secret
  in production), overridable via ENV. When the constant is nil or a
  block omits the attribute the override stays dormant and stock
  one-endpoint behavior applies —
  correct for hosted S3/R2. Adding another S3-compatible provider
  means adding a `storage.yml` block with its own internal + optional
  public endpoint (plus its own constant if the value needs the
  ENV/credential override path). No `/etc/hosts` alias is needed
  anymore.

### 1.3 Setup before starting the dev compose (first time)

1. **Docker + Compose v2** available where you run commands. On an
   immutable OS, the Distrobox needs Docker socket access — see
   `docs/IMMUTABLE_OS_SETUP.md`.
2. **Local credential keys present** (untracked, never commit):
   `config/credentials/development.key` and
   `config/credentials/test.key`. If missing, ask the team lead — never
   copy a production key into a dev/test slot.
3. **Storage public endpoint (optional for same-host browsing):** the
   `rustfs_local` block's `public_endpoint_url` comes from
   `RUSTFS_LOCAL_PUBLIC_ENDPOINT_URL`, which has no coded default —
   dev credentials set it to `http://localhost:9000`, so presigned
   attachment URLs work in the host browser with no setup and no
   `/etc/hosts` alias. When testing from a phone/another device, set
   `rustfs_local_public_endpoint_url` in dev credentials (or the
   `RUSTFS_LOCAL_PUBLIC_ENDPOINT_URL` ENV) to your LAN IP (see §1.2);
   without it, device browsers are signed for localhost — themselves —
   and images fail.
4. **Ports free:** 3000, 4000, 4100, 5432, 5433, 6379, 7700, 8000, 9000,
   9001, 8025.
5. **Build images:** `docker compose build web` (the test service builds
   the same Dockerfile). Rebuild after every `Gemfile.lock` change; code
   changes are served from the bind mount.
6. **Start:** `bin/dev` (foreground; exports the dev master key so compose
   interpolation cannot pick a wrong-environment key from `.env`) or
   `docker compose up -d`. Verify: `curl -s -o /dev/null -w '%{http_code}\n' http://localhost:3000/`
   → `200`/`302`. On a fresh volume (or when `web` will not start), run
   `bin/resetdb` (schema) then `bin/seed` (demo data) first — see
   `docs/PARALLEL_TESTS.md` §4.2. Test workflows: `docs/PARALLEL_TESTS.md` §4.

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
- **Two secrets default to their credential:** `GEMINI_API_KEY` and
  `GOOGLE_CLIENT_ID` / `GOOGLE_CLIENT_SECRET` pass the credential as the default,
  so an unset ENV falls back to the credential instead of pinning the key to
  `nil` (the AI status page would otherwise report "not configured" on a
  machine that already has it). Development does not use the OmniAuth mock
  (see `omniauth.rb`), so Google sign-in depends on this fallback:

```ruby
GEMINI_API_KEY = resolve_env.("GEMINI_API_KEY", Rails.application.credentials.dig(:gemini_api_key))
GOOGLE_CLIENT_ID = resolve_env.("GOOGLE_CLIENT_ID", Rails.application.credentials.dig(:google_client_id))
```

  ENV still wins over the credential, and a missing credential stays `nil`
  ("not configured"). Do not copy this shape to other secrets without the same
  reasoning: for Google it is safe because each environment's credentials file
  holds only that environment's OAuth client (dev client locally, prod client in
  production), so the dev environment never exposes the production secret.

- Typed values coerce at declaration:

```ruby
JOB_CONCURRENCY = resolve_env.("JOB_CONCURRENCY", 1).to_i
```

If a boolean flag is ever added, cast it with `ActiveModel::Type::Boolean` (it treats
`"false"`, `"0"`, `"no"`, `"off"` as false). No boolean env flags exist today:
`SOLID_QUEUE_IN_PUMA` is a plain constant (§3.1).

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
| `CANONICAL_BASE_URL` | `CANONICAL_BASE_URL` | — | `https://skyceer.com` | `app/helpers/home_helper.rb`, homepage SEO |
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
| `JOB_CONCURRENCY` | `JOB_CONCURRENCY` | — | `1` | `config/queue.yml` |
| `REDIS_URL_PRODUCTION` | `REDIS_URL_PRODUCTION` | `redis_url_production` | `redis://127.0.0.1:6379/0` | `config/redis/shared.yml` |
| `REDIS_URL_DEVELOPMENT` | `REDIS_URL_DEVELOPMENT` | `redis_url_development` | `redis://127.0.0.1:6379/0` | `config/redis/shared.yml` |
| `REDIS_URL_TEST` | `REDIS_URL_TEST` | `redis_url_test` | `redis://127.0.0.1:6379/0` | `config/redis/shared.yml` |
| `RUSTFS_LOCAL_ACCESS_KEY_ID` | `RUSTFS_LOCAL_ACCESS_KEY_ID` | `rustfs_local_access_key_id` | `admin` | `config/storage.yml` (`rustfs_local` block) |
| `RUSTFS_LOCAL_SECRET_ACCESS_KEY` | `RUSTFS_LOCAL_SECRET_ACCESS_KEY` | `rustfs_local_secret_access_key` | `password` | `config/storage.yml` (`rustfs_local` block) |
| `RUSTFS_LOCAL_ENDPOINT_URL` | `RUSTFS_LOCAL_ENDPOINT_URL` | `rustfs_local_endpoint_url` | `http://localhost:9000` | `config/storage.yml` (server-side S3 operations; browser presigning uses the block's `public_endpoint_url`) |
| `RUSTFS_LOCAL_PUBLIC_ENDPOINT_URL` | `RUSTFS_LOCAL_PUBLIC_ENDPOINT_URL` | `rustfs_local_public_endpoint_url` | none — credential only (dev `http://localhost:9000`; test `http://storage:9000`; production secret) | `config/storage.yml` (`rustfs_local` block's `public_endpoint_url`) |
| `MISSION_CONTROL_USER` | `MISSION_CONTROL_USER` | `mission_control_user` | `dev` | `mission_control.rb` |
| `MISSION_CONTROL_PASSWORD` | `MISSION_CONTROL_PASSWORD` | `mission_control_password` | `secret` | `mission_control.rb` |
| `SMTP_ADDRESS` | `SMTP_ADDRESS` | `smtp_address` | `localhost` | `config/environments/development.rb` (dev mail → Mailpit service in Docker) |
| `TEST_ENV_NUMBER` | `TEST_ENV_NUMBER` | — | `""` | `meilisearch.rb`, `config/redis/shared.yml`, `spec/retry_helper.rb` (set per parallel worker) |

`CANONICAL_BASE_URL`, `JOB_CONCURRENCY`, and `TEST_ENV_NUMBER` are deliberately **not**
stored in any environment's credentials file: their credential copies duplicated the code
default in development, test, and production, so they were removed (2026-12-26) and
`resolve_env` falls through to the default. The ENV layer still applies (e.g.
`JOB_CONCURRENCY` set in the production stack env).

`ASSUME_SSL` is not env-backed: it is hardcoded `true` in `constants.rb` (a plain
deployment constant that drives `assume_ssl` + `force_ssl` in `config/initializers/ssl.rb`).
`SOLID_QUEUE_IN_PUMA` is the same shape: hardcoded `true` beside `JOB_CONCURRENCY`, read
by `config/puma.rb` (`plugin :solid_queue if SOLID_QUEUE_IN_PUMA`). No compose file sets
it; set it `false` only together with a standalone `bin/jobs` service.

In production `db/seeds.rb` returns early (`Rails.env.production?`), so `db:prepare` on a
freshly created production database (the Docker entrypoint) succeeds without demo seeding
— production global records come from the boot check. Elsewhere seeding is explicit:
`bin/resetdb` is schema-only, then `bin/seed` runs demo data on demand; test databases are
schema-loaded (`parallel:load_schema`), never seeded. The seed-test pipeline still
exercises real seeding via `db:prepare` in the test environment.

### 3.2 Inline-only (documented exceptions)

These files are evaluated before `config/initializers/constants.rb`, outside the initializer
sequence, or by a gem that owns the variable. They repeat the same `ENV → credentials` rule
inline (the eight `POSTGRES_*` values in `database.yml` have no final fallback — the repo
credentials files always carry them); do not add new ones without a comment and a
`bin/check_env` allowlist entry.

| ENV | File | Rule |
|---|---|---|
| `POSTGRES_USER` | `config/database.yml` | ENV → `postgres_user` |
| `POSTGRES_PASSWORD` | `config/database.yml` | ENV → `postgres_password` |
| `POSTGRES_HOST` | `config/database.yml` | ENV → `postgres_host` (service name in dev/test creds) |
| `POSTGRES_PORT` | `config/database.yml` | ENV → `postgres_port` |
| `POSTGRES_QUEUE_USER` | `config/database.yml` | ENV → `postgres_queue_user` |
| `POSTGRES_QUEUE_PASSWORD` | `config/database.yml` | ENV → `postgres_queue_password` |
| `POSTGRES_QUEUE_HOST` | `config/database.yml` | ENV → `postgres_queue_host` |
| `POSTGRES_QUEUE_PORT` | `config/database.yml` | ENV → `postgres_queue_port` (in-network `5432` in dev creds) |
| `RAILS_MAX_THREADS` | `config/database.yml` (pool) | ENV → `5` |
| `TEST_ENV_NUMBER` | `config/database.yml` (test DB suffix) | ENV only |
| `RAILS_LOG_LEVEL` | `config/environments/production.rb` | ENV → `info` |
| `RAILS_LOG_TO_STDOUT` | `config/environments/development.rb` | ENV only |
| `CI` | `config/environments/test.rb` | ENV only |
| `RAILS_MAX_THREADS` | `config/puma.rb` | ENV → `3` |
| `PORT` | `config/puma.rb` | ENV → `3000` |
| `PIDFILE` | `config/puma.rb` | ENV only |
| `BUNDLE_GEMFILE` | `config/boot.rb` | framework |
| `RAILS_ENV` | `spec/rails_helper.rb` | spec bootstrap |

Framework/gem-owned variables are configured with their standard names and are not redeclared:
`RAILS_MASTER_KEY`, `SECRET_KEY_BASE`, `SECRET_KEY_BASE_DUMMY`, `DATABASE_URL` (Rails merges it over
`database.yml`), and `SOLID_CACHE_CONFIG`.

### 3.3 Out of scope

- `mock_api/main.go` — Go dev server with its own port; reads `MOCK_PUBLIC_BASE_URL`
  and `MOCK_RAILS_BASE_URL` from its container environment (`docs/MOCK_API.md`).
- `android/` — `BuildConfig.BASE_URL` comes from the Gradle property `-PskyceerBaseUrl`.
- `docker-compose*.yml`, `Dockerfile`, `.github/workflows/*` — these **set** ENV for
  containers/jobs; they are not readers.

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
`WEBHOOK_BANK_PAYMENT_SECRET`, `WEBHOOK_REDIRECT_PAYMENT_SECRET`, `RUSTFS_LOCAL_SECRET_ACCESS_KEY`,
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
6. Run `bin/check_env`, `bin/rubocop`, and `bin/parallel_rspec spec/initializers/environment_configuration_spec.rb`.

## 7. Verification

```bash
bin/check_env
bin/parallel_rspec spec/initializers/environment_configuration_spec.rb
```

The spec boots Rails in a subprocess and proves ENV precedence, credential fallback,
default fallback, Postgres credential values, integer and boolean coercion,
catalog completeness, and that the guard passes.

Manual smoke (inside the dev container; host Rails boots are retired):

```bash
docker compose exec web bin/rails runner 'puts MEILISEARCH_HOST'                    # http://meilisearch:7700 (from dev credentials)
docker compose exec -e MEILISEARCH_HOST=http://env.test web bin/rails runner 'puts MEILISEARCH_HOST'  # ENV wins
docker compose exec web bin/rails runner 'p Rails.application.config_for("redis/shared")'  # YAML constant
docker compose exec web bin/rails runner 'puts ActiveStorage::Blob.service.class'   # S3 from storage.yml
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
| `app/services/storage/s3_public_endpoint.rb` | Prepend: signs presigned URLs with the public endpoint; server ops stay internal |
| `config/initializers/storage_public_endpoint.rb` | Prepends `S3PublicEndpoint` to `S3Service` |
| `config/redis/shared.yml` | Redis URLs from constants |
| `config/queue.yml` | Solid Queue concurrency from the constant |
| `config/database.yml` | Inline Postgres ENV precedence |
| `bin/check_env` | Guard: raw ENV reads outside the allowlist fail |
| `spec/initializers/environment_configuration_spec.rb` | Precedence + catalog proof |
| `bin/dev` | Starts the dev compose stack (exports the dev master key) |
| `bin/parallel_rspec` / `bin/rspec` / `bin/parallel_reset` + `docker-compose.test.yml` | Test runner overlay (parallel default, single-process rspec, DB reset) |
