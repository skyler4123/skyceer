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

## 5. Not built yet

- DeepSeek/OpenAI adapters (the Go `providers.Adapter` and the Rails setup
  branch are the extension points).
- Conversation persistence, history, feedback, analytics.
- Per-user quotas and credit charging.
- Native mobile app screen; the web page is responsive only.
- Admin editing of provider keys or models; the AI page stays read-only except
  the knowledge sync trigger.
