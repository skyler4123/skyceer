# AI Assistant → Chat

The in-product chat page. Phase 1 is a **general AI proxy**: the assistant answers
questions but cannot see company records, files, permissions, or Skyceer's product
documentation. RAG is a later phase (§9); this document is the parking place for it.

## 1. Shape

Three components, one responsibility each:

| Component | Owns |
|---|---|
| Rails (`Companies::ChatsController`, `Internal::Ai::ChatConfigsController`) | Page access, short-lived browser tokens, provider/model/prompt selection, the provider key |
| Go `ai_stream/` | Stateless SSE proxy: token verification, per-user stream lock, Gemini streaming, canonical SSE |
| `deep-chat` on the page | Message UI, one stream per tab, `AbortController` on stop/new message/unload |

```text
Browser /companies/:id/chat
  -> POST /companies/:id/chat/token          (session cookie + CSRF)
       <- { stream_url, token, expires_at }  TTL 90s; no key/model
  -> POST {stream_url}  Authorization: Bearer <token>
       Go: verify HMAC + claims, acquire the one-stream-per-user lock
  -> GET /internal/ai/chat_config            (X-Internal-Auth + bearer token)
       <- { provider, model, api_key, base_url, system_prompt, limits }
  -> Gemini streamGenerateContent?alt=sse
       <- data: {"text":"..."} ... data: {"done":true}
  -> deep-chat signals.onResponse({text}) ... signals.onClose()
```

The Go service fetches the config **per stream**. There is no cache, so the
provider key exists only for the lifetime of one request.

## 2. Contracts

### 2.1 Browser token

Format: `v1.<base64url(JSON claims)>.<HMAC-SHA256 hex>`, signed with
`AI_STREAM_TOKEN_SECRET`.

```json
{ "aud": "ai-chat", "sub": "<user id>", "emp": "<employee id>", "cid": "<company id>",
  "iat": 0, "exp": 0, "jti": "<uuid>" }
```

- TTL: `Ai::Chat::Config::TOKEN_TTL` (90 seconds).
- The browser gets a fresh token per message; nothing is stored.
- Go verifies signature, version, `aud`, `exp`, and required claims before touching Rails.
- Rails verifies the same token again on the internal call (defense in depth) and confirms
  the employee still belongs to the company.

### 2.2 Internal config

`GET /internal/ai/chat_config`, headers `X-Internal-Auth: <AI_INTERNAL_SECRET>` and
`Authorization: Bearer <token>`. Response is `Cache-Control: no-store`.

```json
{
  "provider": "gemini",
  "model": "gemini-3.5-flash-lite",
  "api_key": "...",
  "base_url": "https://generativelanguage.googleapis.com/v1beta",
  "system_prompt": "...",
  "max_output_tokens": 2048,
  "temperature": 0.6,
  "user_id": "...",
  "company_id": "..."
}
```

Statuses: `401` bad internal secret/token, `403` suspended company, `503` provider key
not configured, `200` otherwise. Errors use `{ "errors": [ ... ] }`.

### 2.3 Stream request and SSE

```json
{ "messages": [{ "role": "user", "content": "..." },
                 { "role": "assistant", "content": "..." }] }
```

- Limits: 64 KB body, 40 messages, 20,000 characters (`requestBodyLimits` on the client too).
- Roles are `user` and `assistant`. The browser maps deep-chat's `ai` to `assistant`.
- Non-SSE failures use `{ "errors": [ ... ] }` with `401/409/413/422/502/503`.
- SSE events: `data: {"text":"..."}`, `data: {"done":true}`, `data: {"error":"..."}`.
  The `error` key is deep-chat's `Response` shape, not the API error contract.
- One active stream per user per Go instance → `409` "Another chat is already active."

## 3. Rails files

| File | Role |
|---|---|
| `app/controllers/companies/chats_controller.rb` | `show` shell + `token` JSON |
| `app/controllers/internal/ai/chat_configs_controller.rb` | Internal config, secret + token checks, suspension, key presence |
| `app/services/ai/chat/config.rb` | Provider/model/prompt/limits/TTL, internal payload |
| `app/services/ai/chat/token.rb` | HMAC issue/verify, audience and expiry |
| `app/policies/companies/chats_policy.rb` | `show?`/`token?` for every employee |
| `config/routes.rb` | `/companies/:id/chat`, `/chat/token`, `/internal/ai/chat_config`, test-only SSE routes |
| `config/initializers/constants.rb` | `AI_STREAM_URL`, `AI_STREAM_TOKEN_SECRET`, `AI_INTERNAL_SECRET` |

The provider key comes from `GEMINI_API_KEY` through `Ai::GeminiService`, so the admin
AI Providers page and the chat page agree on configured/not configured.

### 3.1 Test seam

Feature specs cannot start the Go container. `Rails.env.test?` routes
`POST /test/ai_stream` and `/test/ai_stream_error` to
`TestOnly::AiStreamsController`, which emits the canonical SSE events. The spec points
`AI_STREAM_URL` at it with `stub_const`. Never routed in development or production.

## 4. Go service (`ai_stream/`)

Stdlib only, no `go.sum`. Files: `main.go` (server/CORS/validation/lock), `token.go`,
`controlplane.go`, `gemini.go`, `sse.go`.

| Env | Default | Notes |
|---|---|---|
| `PORT` | `4100` | Keep 4000 for `mock_api` |
| `ALLOWED_ORIGIN` | `http://localhost:3000` | Exact browser origin; no wildcard |
| `RAILS_INTERNAL_URL` | `http://host.docker.internal:3000` | Container → Rails on the host |
| `AI_STREAM_TOKEN_SECRET` | `local_ai_stream_token_secret_2026` | Must equal Rails |
| `AI_INTERNAL_SECRET` | `local_ai_internal_secret_2026` | Must equal Rails |

Behavior:

- `POST /api/v1/chat/stream`, `OPTIONS` preflight, `GET /healthz`.
- CORS is exact-origin; unknown origins get `403` before any work.
- `http.MaxBytesReader` caps the body, then roles/length are validated.
- One stream per `sub` in an in-memory `sync.Mutex` map; released on return.
- Config is fetched before SSE headers; config failures return JSON.
- Gemini is called with the request context, so a browser abort cancels the upstream
  stream. `http.ResponseController.Flush()` pushes each event.
- Transient `500/502/503/504` responses are retried twice (0.5s, then 1s) before the
  stream fails. Connection failures and response-header timeouts (30s) are retried the
  same way. `429` is not retried: a quota does not clear in seconds. The final messages
  are `The AI is busy right now. Try again in a moment.` (5xx) and
  `The AI has reached its usage limit. Try again later or ask your administrator.` (429).
- Logs include user/company ids, provider, and retry status, never the token or key.

## 5. Frontend

`app/javascript/controllers/companies/chats/show_controller.js`
(`Companies_Chats_ShowController`):

- Renders the page header and a height-bounded container; dynamically imports
  `deep-chat` so other pages do not pay for the 378 KB bundle.
- Sets `connect = { stream: true, handler }`, `requestBodyLimits`, intro message,
  placeholder, and semantic CSS-variable styles (`var(--color-*)`) for light/dark.
- Requests a fresh token per message from `POST /companies/:id/chat/token`.
- Aborts the previous `AbortController` before a new stream, on `stopClicked`, and on
  `disconnect()`.
- Parses the SSE buffer by `\n\n`; text → `signals.onResponse({ text })`, error → toast +
  error bubble. The done event ends the handler.
- File attachment buttons are never enabled.

Sidebar: `AI Assistant` is no longer `comingSoon` and contains `Chat`
(`smart_toy`). Helpers: `company_chat_path`, `company_chat_token_path`.

## 6. Security

- The browser never receives the provider key, model, or config; only `stream_url`,
  a 90-second token, and `expires_at`.
- The Go service holds no provider secret at rest; keys live in Rails
  (`GEMINI_API_KEY`) and travel only on the authenticated internal call.
- `AI_INTERNAL_SECRET` holders can read the provider key. Keep the internal endpoint
  private; production must not expose it publicly.
- Tokens are per user/company, short-lived, and audience-bound. Tampered or expired
  tokens fail before Rails or Gemini is contacted.
- Unknown CORS origins are rejected; request bodies are capped; one stream per user.
- Rails and Go both sanitize errors: no key, token, or raw provider body to the browser.

## 7. Running it in development

```bash
docker compose up -d ai-stream        # Go streamer on localhost:4100
IS_LOCAL=true bin/dev                 # Rails + CSS + jobs
```

Open a company → **AI Assistant → Chat**. Requires `GEMINI_API_KEY` (credential or
ENV) and the admin page `Admin → AI Providers` showing the key as configured.

After changing Go code, restart the service (it runs `go run .`):

```bash
docker compose restart ai-stream
```

Go tests (no Go on the host):

```bash
docker compose run --rm --no-deps ai-stream go test ./...
docker compose run --rm --no-deps ai-stream go vet ./...
```

Manual smoke test:

1. Open Chat; send a short question; confirm the answer streams.
2. Click Stop mid-answer; confirm the stream stops and the page stays.
3. Reload; confirm the conversation is gone.
4. Open a second tab, start an answer, then send from the first; confirm one is rejected
   with the "Another chat is already active" message.
5. Remove the Gemini key; confirm `503` / "AI is not configured." rather than a crash.
6. Suspend the company; confirm the page redirects to Top Up and the token is refused.

## 8. Testing

| Layer | Spec |
|---|---|
| Feature (primary) | `spec/features/companies/chats/show_spec.rb` — sidebar link, mount, streamed answer, stream error |
| Service | `spec/services/ai/chat/token_spec.rb` — roundtrip, tamper, expiry, audience, malformed |
| Request | `spec/requests/companies/chats_controller_spec.rb`, `spec/requests/internal/ai/chat_configs_controller_spec.rb` |
| Go | `ai_stream/*_test.go` — token matrix, canonical SSE bytes, Gemini parsing, control-plane headers/errors |

```bash
IS_LOCAL=true bundle exec parallel_rspec -n 14 \
  spec/features/companies/chats \
  spec/services/ai/chat \
  spec/requests/companies/chats_controller_spec.rb \
  spec/requests/internal/ai
```

## 9. Phase 2 — RAG (deferred, not built)

**Why deferred:** retrieval is a system of its own (corpus validation, indexing,
retrieval quality, citations, evaluation). Phase 1 proves the chat path first.

**Corpus contract (already exists):**

- `docs/chatbot/_meta/ingest.yml` is the allowlist; `version` must be bumped when an
  ingested file changes.
- `docs/chatbot/README.md` is the page-doc contract; answers are sidebar-only and must
  never give web addresses.
- Guards: `bin/check_chatbot_docs --strict --verify-index`,
  `bin/build_chatbot_index --check`, `bin/build_chatbot_labels`.
- Corpus size today: ~450 KB of ingested docs, 94 screens documented.

**Decisions still open before implementing RAG:**

1. **Retrieval shape** — provider-managed file store (Gemini file search) vs local
   embeddings + vector search vs whole-corpus context with provider caching.
2. **Scope** — product docs are global; later company-data answers need per-company
   authorization, which this proxy deliberately does not have.
3. **Sync triggers** — recurring Solid Queue job, admin button, or both.
4. **Citation UI** — the SSE `Chunk` type already has room for `sources`; deep-chat
   needs a renderer.
5. **Evaluation** — `docs/chatbot/_meta/eval-questions.yml` is the starting rubric.

**Implementation checklist (do not skip):**

- [ ] `ai_knowledge_documents` table: `file_path`, `sha256_checksum`, `provider`,
      `remote_document_id`, `status`, `synced_at`.
- [ ] `Ai::SyncChatbotDocsJob`: upload new/changed files, delete orphans, throttle calls.
- [ ] Admin trigger + status surface.
- [ ] Session config carries the RAG store id; Go Gemini adapter attaches `file_search`.
- [ ] SSE `Chunk.sources` populated from grounding metadata; FE renders sources.
- [ ] System prompt adds the corpus rules and the no-URL constraint.
- [ ] Eval run against `eval-questions.yml`; wrong answers block release.
- [ ] Credits/quota + per-user rate limit (see §10).
- [ ] Production Go deployment (see §10).

**Do not** stuff ad-hoc page docs into the system prompt as a shortcut. The corpus is
the only source and its guard scripts are what keep answers true.

## 10. Known limits and next work

- No usage quota/credits: AI usage is currently free to companies. Add controller-only
  credit deduction or a quota before broad rollout (see `docs/CREDIT_DEDUCTION.md`).
- Chat uses its own model constant, `Ai::Chat::Config::MODEL`
  (`gemini-3.5-flash-lite`), not `Ai::GeminiService::DEFAULT_MODEL`
  (`gemini-4-hydrogen`). It was chosen for free-tier headroom (15 RPM / 500 RPD
  vs 3 RPM / 20 RPD). Change that one constant to move the chat model; the admin
  page's "default model" still refers to non-chat `Ai::GeminiService` callers.
- Provider availability and quota are external. A valid key can still return `503`
  (model under high demand) or `429` (free-tier quota exhausted); the admin AI
  Providers page can only check key validity, not quota. The streamer retries 5xx and
  connection failures briefly, then shows "busy"; `429` shows "usage limit". Fix by
  enabling billing/quota or changing the model in `Ai::Chat::Config`.
- The Gemini response-header timeout is 30s per attempt, retried twice; the whole
  stream is bounded by the 5-minute request context.
- The one-stream lock is per Go instance. Multiple instances need Redis or a shared
  lock; the current design assumes one instance.
- No conversation history; reload clears it.
- No model selection; changing the model is a Rails deploy.
- `deep-chat`'s built-in UI strings are not translatable; page-supplied copy is.
- Production wiring is not done: `docker-compose.production.yml` has no `ai-stream`
  service, HTTPS origin, Traefik route, or secrets yet. Add all four together.
- Web-only; the Android shell has no Chat screen.

## 11. Related docs

- `docs/AI_PROVIDERS.md` — the provider adapter contract (`Ai::GeminiService`).
- `docs/ENVIRONMENT.md` — the three new constants and precedence.
- `docs/chatbot/README.md` — corpus contract and generators.
- `docs/TODO.md` — phase 2 RAG checklist and item 70 status.
