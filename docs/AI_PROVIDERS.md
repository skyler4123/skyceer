# Third-party AI providers

Rails holds the credential and chooses the provider/model. It does not call an AI
cloud. Every provider request is made by the Go `ai_stream/` service, which owns
the streaming answer, the documentation selector, the corpus, and the key cache.
The admin page (`Admin → AI Providers`) shows the key fingerprint, the streamer's
state, and runs a live connection check through the streamer.

This split keeps Rails threads and memory free for business logic and gives the
provider work to the service built for it. See `docs/AI_CHAT.md` for the full chat
architecture.

## 1. Where the code lives

| File | Responsibility |
|---|---|
| `app/services/ai/chat/config.rb` | Provider, model, base URL, output limits, TTL, usage caps, the runtime payload, the key fingerprint |
| `app/services/ai/chat/token.rb` | Short-lived HMAC token for the Go chat streamer |
| `app/controllers/internal/ai/runtime_configs_controller.rb` | Hands the key/model/limits to Go on the two-secret internal call |
| `app/controllers/internal/ai/chat_authorizations_controller.rb` | Per-stream authorization: employee/company, suspension, key presence |
| `app/services/ai/streamer_client.rb` | Rails → Go `status` and `check` |
| `app/controllers/admin/ai_providers_controller.rb` | Merges Rails config, streamer status, and local usage; proxies the check |
| `app/javascript/controllers/admin/ai_providers/index_controller.js` | Provider card, streamer/corpus/usage blocks, explicit "Check connection" |
| `ai_stream/gemini.go` | `generateContent` (selector), `streamGenerateContent` (answer), `/models` (check), usage metadata |
| `ai_stream/config_cache.go` | In-memory provider config with TTL, stale-keep, and fingerprint |

There is no Rails adapter, no `Ai::Error`, and no registry. A future feature that
needs an AI cloud calls the Go service, not a Rails service object.

## 2. Configuration

Declared once in `config/initializers/constants.rb`:

| Constant | Resolution | Default |
|---|---|---|
| `GEMINI_API_KEY` | `ENV["GEMINI_API_KEY"]` → `Rails.application.credentials.gemini_api_key` | credential `gemini_api_key` (nil when absent) |
| `GEMINI_API_BASE_URL` | `ENV["GEMINI_API_BASE_URL"]` → credential `gemini_api_base_url` → default | `https://generativelanguage.googleapis.com/v1beta` |
| `AI_STREAM_INTERNAL_URL` | `ENV["AI_STREAM_INTERNAL_URL"]` → credential → default | `http://localhost:4100` |

A nil key is a valid **not configured** state. It never crashes boot; the chat
page and the admin card report it. Gemini is the one secret whose default is the
credential itself, so `IS_LOCAL=true` still finds the key (ENV stays ignored in
local mode). See `docs/ENVIRONMENT.md`.

**Rotation:** the key is not editable in the UI and is not stored in the database.
A new key is a deploy (ENV or credential). The streamer picks it up on boot, on
`AI_CONFIG_TTL` (default 10 minutes), on a provider `401/403`, or immediately when
an admin clicks **Check connection**. The card compares the streamer's fingerprint
with Rails' to show in-sync/out-of-sync.

## 3. Runtime contract (Rails → Go)

`GET /internal/ai/runtime_config` with `X-Internal-Auth` and `X-Config-Auth`
(`AI_INTERNAL_SECRET` and `AI_STREAM_TOKEN_SECRET`). Both are required because the
response carries the key.

```json
{
  "provider": "gemini",
  "model": "gemini-3.5-flash-lite",
  "api_key": "...",
  "base_url": "https://generativelanguage.googleapis.com/v1beta",
  "max_output_tokens": 2048,
  "temperature": 0.6,
  "config_version": "<sha256(key)[0,8]>"
}
```

`503 { "errors": ["AI is not configured."] }` when the key is blank. The streamer
never writes the key anywhere; it lives in the process's memory for the stream's
lifetime.

## 4. Admin page

`Admin → AI Providers` (`/admin/ai_providers`) is read-only by design: credentials
own the key, so there is no key input. The card shows:

- **API key** — fingerprint only (`•••• 1a2b3c4d`), never the key.
- **Chat model** — `Ai::Chat::Config::MODEL`.
- **Endpoint** — the Gemini base URL.
- **Streamer** — reachable/unreachable, config in sync/out of sync, refreshed time,
  last provider error, and the last answer's token usage.
- **Documentation context** — corpus version, ingested files, screens, FAQ sets,
  reported by the streamer from the corpus it actually loaded.
- **Usage** — questions today (UTC), last 7 days, per-minute and per-employee-per-day
  caps. These are our local counts; provider quota is not exposed.
- **Check connection** — disabled when no key is configured. The check is proxied
  to the streamer, which refreshes the config from Rails and calls `GET /models`.
  A rejected key is HTTP 200 with `valid: false` and the provider message; an
  unreachable streamer is `503 { errors: [...] }`. Unknown providers return 404.

The Gemini API does not expose quota, billing, or account identity for an API key.
The check honestly stops at key validity, model availability, and per-model token
limits.

## 5. Adding a provider

1. Add the key/base URL constants with `resolve_env` in
   `config/initializers/constants.rb` (ENV > credential > default).
2. Add the provider branch in `ai_stream/gemini.go` (or a new `ai_stream/<name>.go`
   with the same request/stream/`/models` shape) and in `SessionConfig`.
3. Extend `Ai::Chat::Config` with the provider key, model, and base URL selection;
   extend `runtime_payload` only if the new provider needs a different shape.
4. Add the provider to `Admin::AiProvidersController#provider_summary` if the page
   should show it. The hardcoded list is the only registration point.
5. Add the constants to `docs/ENVIRONMENT.md` and
   `spec/initializers/environment_configuration_spec.rb`; run `bin/check_env`.
6. Add Go tests for the request mapping, stream parsing, `/models`, and error
   branches (never the key in an error), plus admin request/feature specs for the
   card.
7. Update `docs/AI_CHAT.md` if the internal contract changes.

## 6. Testing

WebMock is scoped to examples tagged `:webmock` (see `spec/webmock_helper.rb`); it
is not enabled globally because Meilisearch and the mock API use real localhost
HTTP in tests. The admin specs stub the Go endpoints, not Gemini:

```ruby
stub_request(:get, "#{AI_STREAM_INTERNAL_URL}/internal/ai/status")
  .with(headers: { "X-Internal-Auth" => AI_INTERNAL_SECRET })
  .to_return(status: 200, body: { configured: true }.to_json,
             headers: { "Content-Type" => "application/json" })
```

Specs:

- `spec/requests/internal/ai/runtime_configs_controller_spec.rb` — payload,
  two-secret rejection, unconfigured state.
- `spec/requests/internal/ai/chat_authorizations_controller_spec.rb` — token matrix,
  suspension, unconfigured state.
- `spec/requests/admin/ai_providers_controller_spec.rb` — merged payload, in-sync
  comparison, unreachable degrade, check proxy, unknown provider, non-admin redirect.
- `spec/features/admin/ai_providers/index_spec.rb` — corpus/streamer card, valid and
  rejected check, unconfigured state, admin gate.
- `spec/services/ai/chat/config_spec.rb` — runtime payload, fingerprint, limits.
- `ai_stream/*_test.go` — provider request/stream parsing, `/models`, config cache,
  status/check, retry-on-401.

Run:

```bash
IS_LOCAL=true bundle exec parallel_rspec -n 14 \
  spec/requests/admin/ai_providers_controller_spec.rb \
  spec/requests/internal/ai \
  spec/features/admin/ai_providers \
  spec/services/ai/chat

docker compose run --rm --no-deps ai-stream go test ./...
docker compose run --rm --no-deps ai-stream go vet ./...
```

## 7. Operational notes

- Models churn quickly. The admin check reports the models the key actually
  offers and their input/output token limits, without a deploy.
- The check is synchronous end to end: Rails (25s read timeout) → Go (20s context) →
  Gemini `/models`; the status read stays at 5s so a down streamer never stalls the
  admin page. If it ever needs to be long-running, move it to a job and poll;
  do not raise the web request timeout.
- One key per provider, resolved from constants. Per-company keys are not
  supported; that would need a per-company scope on the runtime config and the
  cache, not just a key override.
- The streamer caches one config for the whole process. Multiple replicas each
  pull their own copy; rotating a key means each replica refreshes on its TTL or
  on the check an admin triggers (which reaches one replica unless the admin URL
  is load-balanced).
- The streamer logs selector ids, usage counts, and provider retry status. It never
  logs the key or the question text.

Full architecture, security rules, and the retrieval design: `docs/AI_CHAT.md`.
