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
- Per-user caps: 5 token requests per minute and 50 per company-local day
  (`Ai::Chat::Config::REQUESTS_PER_MINUTE` / `QUESTIONS_PER_DAY`). Over a cap the
  endpoint returns `429 { "errors": [ ... ] }` and no stream starts. Counters live
  in `Rails.global_cache` (Redis, shared across instances); platform staff are
  exempt. The daily cache key embeds the company-local date, so the quota resets at
  the company's midnight, not UTC.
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

### 2.4 Question capture (internal log)

`POST /companies/:company_id/chat/messages` — best-effort, fired by the browser
alongside the token request. One row per submitted question; answers are not
stored in this version.

```json
{ "message": { "content": "How do I add a branch?", "conversation_id": "uuid" } }
```

- `201 { "message": "Question saved.", "id": "<uuid>" }`.
- Blank content `422 { "errors": [...] }`.
- A missing or malformed `conversation_id` is replaced with a server UUID.
- `platform_staff?` returns `204` and stores nothing, so staff testing does not
  pollute the log.
- The row's company comes from `current_company`, the employee from
  `current_employee`, and the language from the `language_code` cookie
  restricted to `PUBLISHED_LOCALES` (default `DEFAULT_LOCALE`).
- `metadata.model` records `Ai::Chat::Config::MODEL` at capture time.
- The request is fire-and-forget on the client: a failure is logged to the
  console and never blocks the answer stream.

## 3. Rails files

| File | Role |
|---|---|
| `app/controllers/companies/chats_controller.rb` | `show` shell + `token` JSON (per-user rate limits) + `record_message` question capture |
| `app/controllers/admin/ai_chat_messages_controller.rb` | Admin-only question log index + triage PATCH |
| `app/models/ai_chat_message.rb` | Question log model: validations, snapshots, label normalization/counts, fingerprint |
| `app/models/concerns/ai_chat_message/search_concern.rb` | Meilisearch index (searchable `content`) |
| `app/controllers/internal/ai/chat_configs_controller.rb` | Internal config, secret + token checks, suspension, key presence |
| `app/services/ai/chat/config.rb` | Provider/model/prompt/output limits/TTL, usage limits and messages, internal payload |
| `app/services/ai/chat/token.rb` | HMAC issue/verify, audience and expiry |
| `app/policies/companies/chats_policy.rb` | `show?`/`token?`/`record_message?` for every employee |
| `config/routes.rb` | `/companies/:id/chat`, `/chat/token`, `/chat/messages`, `/internal/ai/chat_config`, `/admin/ai_chat_messages`, test-only SSE routes |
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
(`smart_toy`). Helpers: `company_chat_path`, `company_chat_token_path`,
`company_chat_message_path`.

### 5.4 Notice and question capture

The page header shows a static notice (no dismiss, no modal):

> Questions you send here are recorded and may be reviewed by Skyceer staff to improve the product. Your company cannot see them.

The Stimulus controller generates one `conversationId` per page mount, extracts
the last `user` message on each submission, and posts it to
`/companies/:id/chat/messages` without awaiting. The capture promise only
`console.warn`s on failure, so the answer always streams. The assistant's
system prompt also says questions are recorded and answers are not stored, so
it cannot deny the logging when asked.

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
- The question log is readable only by `platform_staff?` through
  `/admin/ai_chat_messages`; there is no company route, policy, sidebar item, or
  page-help entry. Companies cannot see their employees' questions.
- Raw question text may contain customer or order details. Only questions (not
  answers) are stored, and the admin page escapes every user-written value.
- `POST /companies/:id/chat/messages` derives the tenant from
  `current_company`; the browser cannot choose another company.

## 7. Running it in development

```bash
docker compose up -d ai-stream        # Go streamer on localhost:4100
IS_LOCAL=true bin/dev                 # Rails + CSS + jobs
```

Open a company → **AI Assistant → Chat**. Requires `GEMINI_API_KEY` (credential or
ENV) and the admin page `Admin → AI Providers` showing the key as configured.

The question log needs its Meilisearch index once after deploy (or after a
search-settings change):

```bash
bin/rails "meilisearch:reindex[AiChatMessage]"
```

The demo seed creates 40 questions across the four demo companies (every triage
status, repeated labels, English and Vietnamese, dates spread over six weeks), so
`/admin/ai_chat_messages` is populated after `db:seed`. Sign in as
`super_admin_1@system.com`. The per-row index jobs run when the job worker starts
with `bin/dev`; to sync immediately after a standalone seed, run
`bin/rails "meilisearch:reindex[AiChatMessage]"`.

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
7. Confirm the Chat page shows the question-recording notice.
8. Open `/admin/ai_chat_messages`; confirm the asked question appears with its
   company and employee, then set a status/label/note and reload.
9. Sign in as a company owner and open `/admin/ai_chat_messages`; confirm the
   redirect to root.

## 8. Testing

| Layer | Spec |
|---|---|
| Feature (primary) | `spec/features/companies/chats/show_spec.rb` — sidebar link, mount, streamed answer, stream error, per-minute limit message, notice, question capture, capture-failure isolation |
| Feature (admin) | `spec/features/admin/ai_chat_messages/index_spec.rb` — list, company filter, triage save + reload, XSS, empty state, owner redirect |
| Model | `spec/models/ai_chat_message_spec.rb` — validations, defaults, snapshots, labels, fingerprint, label counts |
| Service | `spec/services/ai/chat/token_spec.rb`, `spec/services/ai/chat/config_spec.rb` — token matrix, prompt copy |
| Request | `spec/requests/companies/chats_controller_spec.rb` — capture, token rates (minute/day, local-midnight reset, per-user isolation, staff exemption); `spec/requests/admin/ai_chat_messages_controller_spec.rb` — admin API; `spec/requests/internal/ai/chat_configs_controller_spec.rb` |
| Seed | `spec/services/seed/ai_chat_message_service_spec.rb` — demo log volume, statuses, languages, reviewed stamps, fingerprints, dates, conversations, metadata, employee fallback |
| Go | `ai_stream/*_test.go` — token matrix, canonical SSE bytes, Gemini parsing, control-plane headers/errors |

```bash
IS_LOCAL=true bundle exec parallel_rspec -n 14 \
  spec/features/companies/chats \
  spec/features/admin/ai_chat_messages \
  spec/models/ai_chat_message_spec.rb \
  spec/services/ai/chat \
  spec/requests/companies/chats_controller_spec.rb \
  spec/requests/admin/ai_chat_messages_controller_spec.rb \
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

- No credit deduction: AI usage is free to companies. Abuse is bounded by
  per-user caps only — 5 questions/minute and 50 per company-local day
  (`Ai::Chat::Config`), enforced on the token endpoint with `Rails.global_cache`.
  The Gemini key quota is external and managed at the provider; if billing is
  ever needed, add controller-only credit deduction (see `docs/CREDIT_DEDUCTION.md`).
- The caps are global constants: changing them is a deploy. They are per user,
  not per company or per plan.
- The rate-limit counters are fail-open. `RedisCacheStore#increment` is wrapped in
  Rails' `failsafe` and returns `nil` when Redis is unavailable, so a Redis outage
  disables the caps instead of blocking chat (up to the store's 1s timeout per
  token request).
- Question capture fires before the token request, so a question blocked by a cap
  still appears in the internal question log (the answer never streams).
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
- Question capture is best-effort: a failed `POST /chat/messages` loses that row
  from the log but never blocks the answer.
- The log stores raw question text, which may contain customer or order details.
  No retention/purge job, deletion UI, or export exists yet.
- Platform staff do not record their questions (`204`), so staff testing stays
  out of the log.
- No model selection; changing the model is a Rails deploy.
- `deep-chat`'s built-in UI strings are not translatable; page-supplied copy is.
- Production wiring is not done: `docker-compose.production.yml` has no `ai-stream`
  service, HTTPS origin, Traefik route, or secrets yet. Add all four together.
- Web-only; the Android shell has no Chat screen and no AI Questions admin screen.

## 11. AI Questions (Skyceer admin)

`/admin/ai_chat_messages` is the internal triage page. `Admin::ApplicationController`
already redirects non-`platform_staff?` users to root; there is no company-facing
surface for the log.

- Sidebar: **AI Questions** after **AI Providers** (`question_answer`).
- Stats: total, unreviewed, last 7 days, top labels.
- Filters: `q` (Meilisearch, capped at 1,000 ids), company, status, label (jsonb
  containment), language, and a UTC date range. Invalid filters return
  `422 { errors: [...] }`; Meilisearch failures return `503 { errors: [...] }`.
- Table: asked (UTC), company (links to the admin company page), employee,
  question (escaped + tooltip), labels, status, **Review**.
- Triage modal: status, labels (free-form, normalized, max 12, suggestions from
  existing labels), notes. PATCH stamps `reviewed_by` / `reviewed_at`; Save is
  explicit and Cancel closes without saving.
- `AiChatMessage.label_counts` powers the top labels and filter options;
  `content_fingerprint` is stored for future duplicate/"most asked" analysis.

## 12. Related docs

- `docs/AI_PROVIDERS.md` — the provider adapter contract (`Ai::GeminiService`).
- `docs/ENVIRONMENT.md` — the three new constants and precedence.
- `docs/chatbot/README.md` — corpus contract and generators.
- `docs/TODO.md` — phase 2 RAG checklist and item 70 status.
