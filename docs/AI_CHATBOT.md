# Product chatbot (Gemini File Search + Go SSE + Deep Chat)

The in-product product assistant. Rails is the control plane, a standalone Go
service is the streaming data plane, and Deep Chat is only the browser widget.
The assistant answers from `docs/chatbot/`; it never sees company records and
never performs actions.

## 1. Architecture

```text
Browser (Deep Chat)
  │  POST /companies/:id/chat/session            (cookie + CSRF)
  ▼
Rails ── JWT (90s, aud=ai-stream) ────────────────► Browser
  │
  │  GET /internal/ai/sessions/:id  (HMAC)
  ▼
Go streamer ── Gemini streamGenerateContent ──────► Gemini
  ▲                                              (File Search store)
  └── SSE text / sources / done ─────────────────── Browser
```

- Rails owns the Gemini key, the File Search store record, corpus sync, and the
  short-lived JWT.
- Go owns request validation, CORS, one active stream per user, SSE framing,
  and the Gemini adapter.
- The browser never receives the Gemini key or a provider URI.

## 2. Contracts

### 2.1 JWT claims

```json
{
  "sub": "<user uuid>",
  "company_id": "<company uuid>",
  "employee_id": "<employee uuid>",
  "session_id": "<uuid>",
  "tab_id": "<uuid>",
  "aud": "ai-stream",
  "iat": 1765000000,
  "exp": 1765000090,
  "jti": "<uuid>"
}
```

HS256, `AI_STREAM_JWT_SECRET`. Go verifies the signature, `aud`, `exp`, and the
required claims before reading the body.

### 2.2 `POST /companies/:company_id/chat/session`

Request: `{ "tab_id": "<uuid>" }`.

Success 200:

```json
{
  "stream_url": "http://localhost:4100/api/v1/chat/stream",
  "session_id": "<uuid>",
  "token": "<jwt>",
  "expires_at": "2026-12-07T07:30:00Z"
}
```

Failures: `503 { "errors": ["The assistant is not available right now."] }`
when the key or store is missing; `422 { "errors": [...] }` for a blank tab id.

### 2.3 `GET /internal/ai/sessions/:session_id`

Headers: `X-Internal-Timestamp`, `X-Internal-Signature`.
HMAC-SHA256 over `timestamp\nMETHOD\npath\nsha256(body)`; ±30 seconds.

Success 200:

```json
{
  "session_id": "<uuid>",
  "provider": "gemini",
  "model": "gemini-4-hydrogen",
  "api_key": "<secret>",
  "base_url": "https://generativelanguage.googleapis.com/v1beta",
  "rag_store_id": "fileSearchStores/<id>",
  "system_prompt": "...",
  "max_output_tokens": 2048,
  "temperature": 0.2,
  "corpus_version": 3
}
```

Failure: `401 { "errors": ["Unauthorized"] }` for a missing/bad/stale
signature; `503 { "errors": ["The assistant is not available right now."] }`
when not configured. Never log this payload.

### 2.4 `POST http://localhost:4100/api/v1/chat/stream`

Headers: `Authorization: Bearer <jwt>`, `Content-Type: application/json`.
Body:

```json
{
  "session_id": "<uuid>",
  "tab_id": "<uuid>",
  "messages": [{ "role": "user", "text": "Where do I add a product?" }]
}
```

Limits: 64 KB body, 24 messages, 4,000 chars per message, 24,000 chars total.
Roles `user`, `ai`, `assistant`, `model`; the last message must be `user`.

SSE events (`data: <json>\n\n`):

```json
{"text":"Open **Catalog** → **Products**.","done":false}
{"sources":["Catalog → Products"],"done":false}
{"done":true,"usage":{"input_tokens":123,"output_tokens":45}}
{"error":"The assistant is unavailable right now.","done":true}
```

## 3. Configuration

| Constant | ENV | Default |
|---|---|---|
| `AI_CHAT_PROVIDER` | `AI_CHAT_PROVIDER` | `gemini` |
| `AI_CHAT_MODEL` | `AI_CHAT_MODEL` | nil → `Ai::GeminiService::DEFAULT_MODEL` |
| `AI_CHAT_STREAM_URL` | `AI_CHAT_STREAM_URL` | `http://localhost:4100/api/v1/chat/stream` |
| `AI_CHAT_TOKEN_TTL` | `AI_CHAT_TOKEN_TTL` | `90` |
| `AI_CHAT_MAX_OUTPUT_TOKENS` | `AI_CHAT_MAX_OUTPUT_TOKENS` | `2048` |
| `AI_CHAT_TEMPERATURE` | `AI_CHAT_TEMPERATURE` | `0.2` |
| `AI_STREAM_JWT_SECRET` | `AI_STREAM_JWT_SECRET` | dev secret; Go `STREAM_JWT_SECRET` |
| `AI_STREAM_INTERNAL_SECRET` | `AI_STREAM_INTERNAL_SECRET` | dev secret; Go `INTERNAL_SERVICE_SECRET` |
| `AI_CHAT_STORE_DISPLAY_NAME` | `AI_CHAT_STORE_DISPLAY_NAME` | `skyceer-chatbot-<env>` |
| `AI_CHAT_EMBEDDING_MODEL` | `AI_CHAT_EMBEDDING_MODEL` | `models/gemini-embedding-001` |
| `AI_CHAT_SYNC_INTERVAL_SECONDS` | `AI_CHAT_SYNC_INTERVAL_SECONDS` | `0.5` |

The Rails and Go secrets must match. A mismatch fails closed with 401.

## 4. Local run

```bash
docker compose up -d postgres redis stograge websocket meilisearch mock-api ai-streamer
bin/dev
bin/rails ai:chatbot:sync_now
```

If the browser opens Rails through a non-local host (for example the distrobox
address), set `AI_CHAT_STREAM_URL` to that host's port 4100 so the browser can
reach the published Go port.

## 5. Knowledge sync

`Ai::Chat::SyncService` reads `docs/chatbot/_meta/ingest.yml`, then reconciles the
File Search store:

1. Find or create the store (`AI_CHAT_STORE_DISPLAY_NAME`,
   `AI_CHAT_EMBEDDING_MODEL`).
2. List remote documents and match them by the `file_path` custom metadata.
3. Skip a file whose remote SHA-256 matches; otherwise upload it, import it, and
   delete the replaced remote document.
4. Delete remote documents (and DB rows) whose file is no longer in the
   manifest.
5. Record per-file state in `ai_knowledge_documents` and store status in
   `ai_chat_stores`.

The admin **Sync knowledge base** button queues `Ai::Chat::SyncCorpusJob`; the
daily recurring entry runs at 4am. A second run with an unchanged corpus uploads
nothing. The store row is touched while the sync runs, and a recent `syncing`
row blocks a duplicate job.

## 6. Security

- The Gemini key is server-side only. The browser never receives it.
- The browser receives a 90-second HS256 JWT (`aud=ai-stream`) that Go verifies
  before reading a request body.
- Go calls Rails with an HMAC over timestamp, method, path, and body digest;
  signatures older than 30 seconds are rejected.
- The internal setup response contains the key, so `/internal/*` must stay off
  the public ingress. The HMAC is not a replacement for network isolation.
- Provider errors are sanitized; the API key is never logged or returned to the
  browser. Source chips are document display names (sidebar labels), not
  provider URIs.

## 7. Tests

```bash
docker compose run --rm --no-deps ai-streamer go test ./...
IS_LOCAL=true bundle exec parallel_rspec -n 14 spec/features/companies/chats/show_spec.rb
IS_LOCAL=true bundle exec parallel_rspec -n 14 spec/features/admin/ai_providers/index_spec.rb
IS_LOCAL=true bundle exec parallel_rspec -n 14 spec/services/ai/chat spec/services/ai/gemini_service_spec.rb
IS_LOCAL=true bundle exec parallel_rspec -n 14 spec/requests/companies/chats_controller_spec.rb spec/requests/internal/ai/sessions_controller_spec.rb
```

## 8. Not built yet

- DeepSeek/OpenAI adapters (the Go `providers.Adapter` and the Rails setup
  branch are the extension points).
- Conversation persistence, history, feedback, analytics.
- Per-user quotas and credit charging.
- Native mobile app screen; the web page is responsive only.
- Admin editing of provider keys or models; the AI page stays read-only except
  the knowledge sync trigger.
