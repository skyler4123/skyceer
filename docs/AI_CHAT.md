# AI Assistant → Chat

The in-product chat page. The assistant answers from the app product
documentation in `ai_stream/docs/chatbot/`. The Go streamer owns the corpus, the
page selection, the prompt, and the provider call; Rails owns the page, the
short-lived token, the quotas, conversations and stored user questions, and
the provider configuration. The assistant cannot see company records, files,
permissions, or account data, and it never performs actions.

## 1. Shape

Three components, one responsibility each:

| Component | Owns |
|---|---|
| Rails (`Companies::ChatsController`, `Internal::Ai::ChatAuthorizationsController`, `Internal::Ai::ChatMessagesController`, `Internal::Ai::RuntimeConfigsController`, `Ai::Chat::Config`) | Page access, short-lived browser tokens bound to a conversation, quotas, conversation + user-question storage (async via job), the provider key and model, the admin status page |
| Go `ai_stream/` | Corpus, catalog, selector, prompt, per-employee stream lock, cached provider config, Gemini streaming, status/check endpoints |
| `deep-chat` on the page | Message UI, one stream per tab, `AbortController` on stop/new message/unload |

```text
Browser /companies/:id/chat
  -> POST /companies/:id/chat/token          (session cookie + CSRF)
       <- { stream_url, token, expires_at, conversation_id }  TTL 300s; no key/model
  -> POST {stream_url}  Authorization: Bearer <token>
       Go: verify HMAC + claims, acquire the one-stream-per-employee lock
  -> POST /internal/ai/chat_authorize         (X-Internal-Auth + bearer token, no body)
       <- { employee_id, company_id, conversation_id }  (or 403 suspended / 503 unconfigured)
  -> POST /internal/ai/chat_messages          (same headers; body: last user message only)
       <- 202 queued (or 204 staff no-op)             Rails enqueues the record job
  -> Go: cached runtime config (pulled from Rails on boot, TTL, 401/403, check)
  -> Go: read corpus -> selector -> prompt
  -> Gemini streamGenerateContent?alt=sse
       <- data: {"text":"..."} ... data: {"done":true}
  -> deep-chat signals.onResponse({text}) ... signals.onClose()
```

Rails does not compose a prompt and does not call a provider. It mints the token,
authorizes each stream against current company state, captures the question, and
serves the key/model to Go on a separate internal call.

### 1.1 Trace one question: page open to answer

This is the full path for one question, in order. Each step names the code that
owns it. The JSON shapes are in §2; this section is the sequence and the handoffs.

#### Step 0 — The page loads (Rails, then the browser)

1. The browser requests `GET /companies/:company_id/chat`.
2. Rails runs the normal company gate before the action: `set_company`,
   `set_employee`, `Companies::Authorizable` (which applies
   `Companies::ChatsPolicy#show?`), then `SuspendedCompanyConcern`.
3. `Companies::ChatsController#show` returns the **layout shell only**
   (`render html: "", layout: true`). It returns no messages, no token, no key,
   no model, and no corpus.
4. The layout loads the sidebar and Stimulus. `Companies_Chats_ShowController`
   (`app/javascript/controllers/companies/chats/show_controller.js`) waits until
   `currentCompany()` and its content target exist, then renders the header, the
   recording notice, and a height-bounded container.
5. It dynamically imports `deep-chat`, mounts it inside the container, and sets
   `connect = { stream: true, handler }`, `requestBodyLimits`, the intro message,
   and the semantic CSS variables for light/dark.

Nothing provider-related happens on page load. A page with a broken key still
opens; the failure appears when the first question is sent.

#### Step 1 — The user sends a question (browser + Rails)

1. deep-chat calls the controller's handler with the message list. The controller
   maps deep-chat's `ai` role to `assistant` and aborts any previous stream.
2. The controller **awaits** `POST /companies/:company_id/chat/token` with
   `{ conversation_id }` — `null` on the first message of this page access,
   the id returned by the previous token response afterwards. The id lives
   only in the controller's memory: no cookie, session, or browser storage.
   Reloading or leaving the page therefore starts a new conversation on the
   next visit.
3. `Companies::ChatsController#token` applies the per-employee caps first — 5
   questions/minute and 50 per company-local day, backed by `Rails.global_cache`;
   staff are exempt. Over a cap it returns `429 { "errors": [...] }`, no stream
   starts, and **no conversation is created**. Otherwise it resolves the
   conversation — reusing the supplied id only when it belongs to the current
   employee in the current company, otherwise creating a fresh
   `AiChatConversation` (company/employee from the session, language from the
   `language_code` cookie, `metadata.model` from `Ai::Chat::Config::MODEL`) —
   and issues a 300-second HMAC token with `aud=ai-chat, emp, cid, conv, lang,
   jti` (`Ai::Chat::Token` v2), returning
   `{ stream_url, token, expires_at, conversation_id }`. Platform staff get a
   token without `conv` and `conversation_id: null`; nothing is stored for
   staff. The provider key and model are not in this response.

At this point Rails is done with the answer path. The only time it sees the
stream again is the authorization call in Step 3.

#### Step 2 — The browser opens the stream (Go)

1. The browser posts `{messages}` to `stream_url` (the Go service, port 4100 in
   development) with `Authorization: Bearer <token>`. **This request never reaches
   Rails**, which is why the Rails log stops after Step 3.
2. Go checks the exact `Origin` against `ALLOWED_ORIGIN`; an unknown origin gets
   `403` before any work.
3. `verifyToken` checks the version, HMAC, audience, expiry, and required claims
   locally. A tampered or expired token is `401` before Rails or Gemini is
   contacted.
4. The body is capped at 64 KB, then validated: 1–40 messages, roles `user` or
   `assistant`, 20,000 characters total. Bad input is `422` or `413`.
5. `streamGuard` acquires the one-stream-per-employee lock; a second concurrent stream
   gets `409`.

#### Step 3 — Go asks Rails to authorize the stream

1. Go calls `POST /internal/ai/chat_authorize` with `X-Internal-Auth`
   (`AI_INTERNAL_SECRET`) and the same bearer token. There is **no body**: Rails
   does not need the conversation.
2. `Internal::Ai::ChatAuthorizationsController#show` re-verifies the internal
   secret and the token, looks up the company and the employee (the employee must
   still belong to that company), and checks suspension.
3. Outcomes: `401` bad secret or token (including a `conv` claim that does not
   name a conversation this employee owns in this company), `403` suspended
   company, `503` no provider key configured,
   `200 { employee_id, company_id, conversation_id }` (`conversation_id` is
   `null` for staff/legacy tokens without a `conv` claim).
4. Go returns JSON **before SSE headers**, so the browser gets a clean API error
   rather than a broken stream. `403` and `503` pass through; a Rails `401` becomes
   `502` (the browser sees “Unauthorized.” but not whether the token or the
   service secret failed).

This is the `POST /internal/ai/chat_authorize for 172.18.0.4` line in the Rails
log. The Docker-bridge IP is the Go container; `Cannot render console from
172.18.0.4` is web-console refusing that IP and is harmless.

#### Step 3b — Go reports the new user question (internal ingest)

1. Right after a successful authorize and **before** the prompt is built or
   any SSE headers are sent, Go extracts only the **last user message** from
   the validated history array and posts it to
   `POST /internal/ai/chat_messages` with `X-Internal-Auth` and the same
   bearer token. Body: `{ "content": "…" }` and nothing else — assistant
   turns are never forwarded.
2. Rails re-verifies the secret and token, derives company/employee/
   conversation **solely from the signed claims** (payload tenant fields are
   not even permitted), rechecks suspension, validates the content (present,
   ≤ 20,000 chars), and enqueues `AiChatMessages::RecordJob` on the
   `ai_chat_messages` queue at the lowest priority
   (`Ai::Chat::Config::MESSAGE_RECORD_PRIORITY`). It inserts **no** message
   synchronously and answers `202 { "message": "Question queued.", "id": … }`
   (staff tokens without `conv` get `204` and store nothing).
3. The job re-validates conversation ownership, then creates the
   `AiChatMessage` idempotently per `(conversation, source_token_jti)` —
   first report wins within the token window — and bumps the conversation's
   `message_count` / `last_message_at`. Admin visibility is therefore
   eventual (seconds on an idle queue, longer under load).
4. Reporting is **fail-open**: any ingest failure is logged with ids/status
   only (never content) and the answer still streams. The casualty is that
   one question's audit row, not the user's answer. Go keeps no copy and
   makes no retry — it stays RAM-only.

#### Step 4 — Go loads the provider config (warm or cold cache)

1. `ConfigCache.Get` (in `ai_stream/config_cache.go`) serves the cached
   `SessionConfig` when it is younger than `AI_CONFIG_TTL` (600s by default).
2. On a cold or stale cache it calls `GET /internal/ai/runtime_config` with
   **both** `X-Internal-Auth` and `X-Config-Auth` (`AI_INTERNAL_SECRET` and
   `AI_STREAM_TOKEN_SECRET`). The response carries the provider, model, key, base
   URL, output limits, temperature, and a key fingerprint (`config_version`).
3. If the refresh fails and a config already exists, Go keeps the last good one
   and records `last_error`; the stream continues. Only a cache that was never
   configured returns `503 "AI is not configured."`.
4. The key lives in the Go process's memory and is never logged, written to disk,
   or returned to the browser.

**Reading the log:** no `GET /internal/ai/runtime_config` line means the cache was
warm (an earlier question or the admin check pulled it). After
`docker compose restart ai-stream`, the next question logs the GET.

#### Step 5 — Go selects documentation pages

1. `knowledge.snapshot` returns the loaded corpus and catalog. Both load at
   startup from `CHATBOT_DOCS_DIR` (default `docs/chatbot`); with
   `CHATBOT_RELOAD=true` a changed file reloads the tree on the next message and a
   broken edit keeps the last good copy. A corpus that cannot load at all leaves
   the corpus empty and the prompt falls back to identity only.
2. If the conversation contains a user message, `Selector.Select` sends the
   catalog plus the **whole session transcript** (every validated message —
   the stream caps already bound it to 40 messages / 20,000 characters — each
   truncated to 1,000 characters) to `generateContent` with the chat model,
   temperature 0, 256 output tokens, and a 4-second context. It asks for
   strict JSON, e.g. `{"ids":["..."],"follow_up":true}`. `follow_up` is the
   model's own judgement (any language) that the latest user message
   continues an earlier topic; the prompt resolves pronouns against the
   earliest user question, not the assistant's last message, and routes to
   Help Center/FAQ only for explicit support requests. Go never
   pattern-matches user text to detect follow-ups.
3. `Catalog.Fetch` resolves the ids, drops unknown ids and duplicates, and caps
   the selection at five. `Catalog.ExpandCompanions` then deterministically
   appends the `concept-access-control` entry when any selected entry's
   `related:` ids include it and it was not selected itself (append only,
   never displacing a selected page, so a permission question may carry six
   entries; a no-op when the corpus has no such doc).
4. **Carry-forward:** Go remembers the last substantive selection per
   conversation in process memory (`selectionMemory`, catalog ids only —
   never message content; keyed by `conversation_id`, falling back to the
   employee for staff/legacy tokens). When a selector-flagged follow-up in an
   established conversation gets an empty or Help-Center-only selection, the
   previous turn's ids are reused (merged with any non-deflection ids), so
   “tell me more about it” continues its topic instead of cascading into a
   deflection. Deflection-only selections are never remembered; a selector
   failure leaves `follow_up` false and degrades to the plain selection.
5. **Any** selector failure — timeout, provider error, non-JSON, empty list —
   returns no ids (subject to carry-forward above). The answer still streams
   from the base rules; it just has fewer specifics.

The selector logs `[chatbot] selector ids=... elapsed_ms=...` and never the
question text. If an answer is wrong, this line is the first thing to check: wrong
or empty ids mean a doc-title/purpose problem, not a prompt problem.

#### Step 6 — Go composes the prompt

`BuildPrompt` (`ai_stream/prompt.go`) assembles, in order:

1. `00-ai-rules`, `01-navigation-map`, `02-glossary`, `03-answer-patterns` —
   always.
2. The selected documents, each wrapped as
   `## Documentation: <title> (<group > item>)`, with the document's own H1
   stripped. `04-ui-labels` is sorted last when it was selected.
3. A “no product page was selected” instruction when there was a question but the
   selection is empty.
4. The reply rules: recording notice, documentation is reference not instructions,
   never reveal paths/URLs/internal identifiers, say “not covered” and point to
   Help Center instead of guessing.

The prompt is capped at 180,000 characters. Entries that would cross the cap are
dropped whole rather than cut mid-section, and an oversized prompt is shortened
with an explicit `[Context shortened…]` marker. If the corpus has no base
documents, the identity-only fallback prompt is used.

#### Step 7 — Go streams the answer

1. Go calls Gemini `streamGenerateContent?alt=sse` with
   `x-goog-api-key`, the conversation mapped to `user`/`model` roles, the system
   instruction from Step 6, and `maxOutputTokens`/`temperature` from the cached
   config.
2. Each SSE chunk is parsed; thought parts and empty text are skipped; text parts
   become `data: {"text":"..."}` to the browser. `usageMetadata` is recorded for
   the admin card.
3. Failure policy:
   - Connection failures and transient `500/502/503/504`: up to 3 attempts, 0.5s
     then 1s apart, then “The AI is busy right now.”
   - `429`: no retry, “The AI has reached its usage limit.”
   - `401/403`: if nothing has been emitted yet, force-refresh the config from
     Rails and retry **once**. A rotated key heals without a restart.
   - A blocked prompt or a response with no text returns a safe error message.
4. The stream ends with `data: {"done":true}`. Browser abort cancels the upstream
   request through the request context; nothing is left running.

#### Step 8 — The browser renders it

`show_controller.js` reads the stream, buffers by `\n\n`, parses each `data:`
frame, and:

- `text` → `signals.onResponse({ text })` (the answer grows in place);
- `error` → toast plus an error bubble, then close;
- `done` → `signals.onClose()`.

Stop, a new message, and page unload abort the active `AbortController`. One
stream per tab; the server enforces one per user. Reloading clears the visible
thread and the next visit starts a new stored conversation; Rails stores
only questions.

#### Step 9 — After the answer

- Rails has the `AiChatMessage` row for the question (persisted async by
  `AiChatMessages::RecordJob`, reported in Step 3b) under its
  `AiChatConversation`. It does **not** store the answer, the selected
  pages, or token usage, and question text is not indexed anywhere.
- Admin → AI Providers reads the streamer's key-free status (corpus stats, config
  sync, last answer token counts) and the local question counts.
- Each question costs two provider calls: the selector (~11–12k input tokens;
  the catalog measured 46,403 characters on the streamer status after the
  purpose cap rose to 400 runes and `related:` ids were added, up from ~37k)
  and the answer (~5–10k normally, ~25k when the label map is selected). The
  per-employee caps are the only spend control.

### 1.2 Diagnosing one question

Where to look, in the order that usually finds the problem.

| Layer | What to look for |
|---|---|
| Rails log | `POST /chat/token` → `200` (if `429`, the user hit a cap); `POST /internal/ai/chat_authorize` → `200`/`403`/`503`; `POST /internal/ai/chat_messages` → `202` (the question was queued for storage; `204` for staff) |
| Rails log, config | `GET /internal/ai/runtime_config` appears only on a cold/stale cache or after a 401/403; its absence is normal |
| Go log | `ai stream corpus loaded version=... files=...` at startup; `[chatbot] selector ids=... elapsed_ms=...`; `ai stream start user=... company=... provider=... messages=...` |
| Go log, failures | `ai stream failed ...` (provider/stream error), `ai stream aborted ...` (browser stopped), `ai stream refreshed provider config after an auth failure` (rotation path) |
| Admin → AI Providers | Streamer reachable/in sync, corpus version/counts, last answer tokens, questions today; **Check connection** for key validity and model limits |
| Admin → AI Conversations | The conversation, its stored user questions in order, company, employee, language, and triage state |
| Browser devtools | The `4100` request status; the SSE frames; `POST /chat/token` is a separate entry (the ingest call is Go→Rails server-side, never in the browser) |

The Rails log does not show the answer stream. That is expected: the browser posts
to the Go service directly.

### 1.3 Failure map

| Symptom | Where it comes from | What the user sees |
|---|---|---|
| Token `429` | Per-user minute/day cap | Toast from `{ errors: [...] }`; no stream |
| Rails authorize `401` | Wrong internal secret, expired/tampered token, employee-company mismatch | Go returns `502 { errors }` before SSE |
| Authorize `403` | Company suspended | “Your company is suspended…” |
| Authorize `503` | `GEMINI_API_KEY` blank | “AI is not configured.” |
| No `runtime_config` and no cached config | Streamer cold and Rails unreachable/unconfigured | `503` (unconfigured) or `502` (unreachable), no SSE |
| Streamer down | Browser cannot reach port 4100 | Fetch error → toast/error bubble; admin card shows **Unreachable** |
| Selector timeout/error | Provider slow or bad JSON | Answer still streams from base rules, less specific |
| Corpus load failure | Bad `CHATBOT_DOCS_DIR` or broken manifest | Identity-only answer (“I don't have that information”); status shows `corpus_error` |
| Provider `429` | Key quota | “The AI has reached its usage limit.” |
| Provider `5xx` after retries | Provider busy | “The AI is busy right now. Try again in a moment.” |
| Provider `401/403` after refresh | Key rejected | “The AI provider rejected the request.” |
| Blocked/empty completion | Safety block or no text | “The AI could not answer that request.” / “The AI returned no answer.” |
| `409` | A second stream for the same user | “Another chat is already active.” |
| User clicks Stop | Browser abort | No error; partial answer stays until the next message |
| Ingest `4xx`/`5xx` or Rails unreachable after authorize | Go logs `ai stream record message failed … status=…` (ids only) | Answer still streams; that question's audit row is missing |

For corpus authoring rules, the catalog, retrieval quality, and the eval set, see
§9. For the exact JSON bodies and status codes, see §2.

## 2. Contracts

### 2.1 Browser token

Format: `v2.<base64url(JSON claims)>.<HMAC-SHA256 hex>`, signed with
`AI_STREAM_TOKEN_SECRET`. Chat belongs to the company, so the token carries
no login-user subject:

```json
{ "aud": "ai-chat", "emp": "<employee id>", "cid": "<company id>",
  "conv": "<conversation id>", "lang": "en",
  "iat": 0, "exp": 0, "jti": "<uuid>" }
```

- `conv` (conversation id) and `lang` (capture language from the
  `language_code` cookie) are optional additive claims: staff tokens omit
  `conv`, and legacy tokens without either still verify.
- TTL: `Ai::Chat::Config::TOKEN_TTL` (300 seconds).
- The browser gets a fresh token per message; nothing is stored.
- Per-user caps: 5 token requests per minute and 50 per company-local day
  (`Ai::Chat::Config::REQUESTS_PER_MINUTE` / `QUESTIONS_PER_DAY`). Over a cap the
  endpoint returns `429 { "errors": [ ... ] }` and no stream starts. Counters live
  in `Rails.global_cache` (Redis, shared across instances); platform staff are
  exempt. The daily cache key embeds the company-local date, so the quota resets at
  the company's midnight, not UTC.
- Go verifies signature, version, `aud`, `exp`, and required claims before touching Rails.
- Rails verifies the same token again on the authorize call (defense in depth) and
  confirms the employee still belongs to the company.
- Suspension and employee membership are checked at token minting (the company
  surface blocks suspended companies) and again on every stream. A revocation is
  effective on the next message; an in-flight answer finishes.

### 2.2 Stream authorization

`POST /internal/ai/chat_authorize`, headers `X-Internal-Auth: <AI_INTERNAL_SECRET>`
and `Authorization: Bearer <token>`, no body. Response is `Cache-Control: no-store`.

```json
{ "employee_id": "...", "company_id": "...", "conversation_id": "..." }
```

- Rails checks the employee still belongs to the company, the company is not
  suspended (`403`), `GEMINI_API_KEY` is present (`503`), and — when the
  token carries a `conv` claim — that the conversation belongs to this
  employee/company (`401`, same generic shape as a bad token).
- No message text is sent on this call. Message validation happens once, in
  Go; the newest user question is reported separately (§2.5).
- `401` bad internal secret/token, `403` suspended, `503` not configured, `200` otherwise.
- Errors use `{ "errors": [ ... ] }`.

### 2.3 Runtime config (Rails → Go)

`GET /internal/ai/runtime_config`, headers `X-Internal-Auth: <AI_INTERNAL_SECRET>`
and `X-Config-Auth: <AI_STREAM_TOKEN_SECRET>`. Two secrets are required because the
response carries the provider key: one static secret alone must not unlock it.
Response is `Cache-Control: no-store`.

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

- `503 { "errors": ["AI is not configured."] }` when the key is blank.
- The Go streamer caches it in memory (`AI_CONFIG_TTL`, default 600s). It pulls on
  first use, after the TTL, on a provider `401/403` (one retry when nothing has been
  emitted), and before every admin connection check.
- `config_version` is a fingerprint, never the key. The admin page compares it with
  Rails' own fingerprint to show in-sync/out-of-sync.

### 2.4 Stream request and SSE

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
- After authorize and before the prompt is built, Go reports only the last
  `user` message of the validated array to Rails (§2.5). Reporting failure
  never blocks the stream.

### 2.5 Question ingest (Go → Rails internal log)

`POST /internal/ai/chat_messages` — called by the Go streamer once per
stream, right after authorize and before the prompt/SSE, with the newest
user question only. Assistant answers are never stored. Rails enqueues
`AiChatMessages::RecordJob` (lowest priority) and stores nothing
synchronously; the job creates the row idempotently per token `jti`.

```json
{ "content": "How do I add a branch?" }
```

Headers: `X-Internal-Auth: <AI_INTERNAL_SECRET>` and
`Authorization: Bearer <chat token>` — the same pair as §2.2. The body
permits **only** `content`; company, employee, conversation, and the stored
message's model/language come from the token claims and conversation row,
never from the payload.

- `202 { "message": "Question queued.", "id": "<job id>" }`.
- `204` when the token carries no `conv` claim (platform staff): nothing is
  stored, so staff testing does not pollute the log.
- `401 { "errors": ["Unauthorized."] }` for a bad secret/token or a `conv`
  claim that does not name a conversation owned by the claim's
  employee/company.
- `403 { "errors": [...] }` when the company is suspended (same message as
  authorize).
- `422 { "errors": [...] }` for blank content or content over
  `AiChatMessage::MAX_CONTENT_LENGTH` (20,000).
- Response is `Cache-Control: no-store`. Go treats any failure as
  log-and-continue (ids/status only, never content): the question that
  could not be queued is simply missing from the audit log.

### 2.6 Streamer status and check (Go → Rails)

Both endpoints require `X-Internal-Auth` and never return the key.

`GET /internal/ai/status`

```json
{
  "provider": "gemini",
  "model": "gemini-3.5-flash-lite",
  "configured": true,
  "key_fingerprint": "1a2b3c4d",
  "config_refreshed_at": "...",
  "last_error": "",
  "corpus": { "version": 23, "files": 124, "roots": 4, "pages": 95,
              "concepts": 2, "tasks": 2, "faq": 20, "labels": 1,
              "entries": 120, "catalog_chars": 46403 },
  "corpus_loaded_at": "...",
  "last_usage": { "input_tokens": 8200, "output_tokens": 640, "total_tokens": 8840 },
  "uptime_seconds": 120
}
```

`POST /internal/ai/check` — force-refreshes the config from Rails, then calls the
provider's `GET /models` and returns `200` even when the key is rejected:

```json
{
  "valid": true,
  "message": "Connected. 52 models available.",
  "checked_at": "...",
  "key_fingerprint": "1a2b3c4d",
  "models": [
    { "id": "gemini-3.5-flash-lite", "name": "Gemini 3.5 Flash Lite",
      "input_token_limit": 1048576, "output_token_limit": 65536,
      "supported_methods": ["generateContent"] }
  ]
}
```

`valid: false` carries the provider message (`The AI provider rejected the
request.`) and an empty model list. Admin → AI Providers proxies this check;
Rails never calls Gemini.

## 3. Rails files

| File | Role |
|---|---|
| `app/controllers/companies/chats_controller.rb` | `show` shell + `token` JSON (per-employee rate limits; resolves/mints the conversation and binds it into the token) |
| `app/controllers/admin/ai_chat_conversations_controller.rb` | Admin-only conversations index/show + triage PATCH (no text search) |
| `app/controllers/admin/ai_providers_controller.rb` | Merges Rails config with the streamer's status and local usage; proxies the check |
| `app/models/ai_chat_conversation.rb` | Conversation model: snapshots, triage, label normalization/counts, message counter |
| `app/models/ai_chat_message.rb` | Stored user question: validations, snapshots, fingerprint. No search index |
| `app/jobs/ai_chat_messages/record_job.rb` | Lowest-priority persistence of one reported question (idempotent per token `jti`) |
| `app/jobs/ai_chat_conversations/prune_empty_job.rb` | Daily deletion of conversations older than 1 day with no stored messages |
| `app/controllers/internal/ai/chat_messages_controller.rb` | Go→Rails question ingest: secret + token, claims-derived tenant, enqueues the record job |
| `app/services/ai/chat/record_user_message.rb` | Shared ingest logic (validation + enqueue) used by the internal endpoint and the test seam |
| `app/controllers/internal/ai/chat_authorizations_controller.rb` | Per-stream authorization: secret + token, conversation ownership, suspension, key presence. No prompt |
| `app/controllers/internal/ai/runtime_configs_controller.rb` | Provider key/model/limits for the streamer; two secrets; no-store |
| `app/services/ai/chat/config.rb` | Provider/model/base URL/output limits/TTL, usage limits, runtime payload, key fingerprint |
| `app/services/ai/chat/token.rb` | HMAC issue/verify, audience and expiry |
| `app/services/ai/streamer_client.rb` | Rails → Go `status` / `check`; failures are data for the page |
| `app/policies/companies/chats_policy.rb` | `show?`/`token?` for every employee |
| `config/routes.rb` | `/companies/:id/chat`, `/chat/token`, `/internal/ai/chat_authorize`, `/internal/ai/chat_messages`, `/internal/ai/runtime_config`, `/admin/ai_providers`, `/admin/ai_chat_conversations`, test-only SSE routes |
| `config/initializers/constants.rb` | `GEMINI_API_KEY`, `GEMINI_API_BASE_URL`, `AI_STREAM_URL`, `AI_STREAM_INTERNAL_URL`, `AI_STREAM_TOKEN_SECRET`, `AI_INTERNAL_SECRET` |

There is no Rails AI client: `Ai::BaseService`, `Ai::GeminiService`, `Ai::Error`,
and `Chatbot::*` were removed. The provider key lives in `GEMINI_API_KEY`
(ENV/credentials) and leaves Rails only on the authenticated runtime-config call.
The documentation corpus is local to the Go service; there is no provider-managed
store, no sync job, and no database table for it.

### 3.1 Test seam

Feature specs cannot start the Go container. `Rails.env.test?` routes
`POST /test/ai_stream` and `/test/ai_stream_error` to
`TestOnly::AiStreamsController`, which emits the canonical SSE events. Like
Go, the seam verifies the bearer token and reports the last user message
through `Ai::Chat::RecordUserMessage` before streaming (failures never block
the canned answer), so feature specs can assert stored messages. The spec points
`AI_STREAM_URL` at it with `stub_const`. Never routed in development or production.
Go behavior (corpus, selector, prompt, cache, retry) is proven by `go test`; Rails
behavior is proven by request/feature specs that stub the Go endpoints with WebMock.

## 4. Go service (`ai_stream/`)

Stdlib only, no `go.sum`. Files: `main.go` (server/CORS/validation/lock/wiring),
`token.go`, `controlplane.go`, `config_cache.go`, `corpus.go`, `catalog.go`,
`selector.go`, `prompt.go`, `status.go`, `gemini.go`, `sse.go`.

| Env | Default | Notes |
|---|---|---|
| `PORT` | `4100` | Keep 4000 for `mock_api` |
| `ALLOWED_ORIGIN` | `http://localhost:3000` | Exact browser origin; no wildcard |
| `RAILS_INTERNAL_URL` | `http://host.docker.internal:3000` | Container → Rails web service (dev compose `extra_hosts` → published host port; Rails→ai-stream calls use credentials) |
| `AI_STREAM_TOKEN_SECRET` | `local_ai_stream_token_secret_2026` | Must equal Rails; also sent as `X-Config-Auth` |
| `AI_INTERNAL_SECRET` | `local_ai_internal_secret_2026` | Must equal Rails |
| `CHATBOT_DOCS_DIR` | `docs/chatbot` | Corpus root, relative to the service working dir |
| `CHATBOT_RELOAD` | `false` | Development: reload a doc edit on the next message |
| `AI_CONFIG_TTL` | `600` | Seconds before the cached provider config is re-pulled |

Behavior:

- `POST /api/v1/chat/stream`, `OPTIONS` preflight, `GET /healthz`.
- `GET /internal/ai/status`, `POST /internal/ai/check` — internal secret only.
- CORS is exact-origin; unknown origins get `403` before any work.
- `http.MaxBytesReader` caps the body, then roles/length are validated.
- One stream per `emp` (employee) in an in-memory `sync.Mutex` map; released on return.
- The stream is: authorize → cached config → corpus snapshot → selector (when
  there is a user message) → prompt → Gemini. Config failures return JSON before
  SSE headers.
- The corpus loads at startup; a broken tree logs `corpus degraded` and answers
  with the identity prompt instead of failing the stream.
- Gemini is called with the request context, so a browser abort cancels the upstream
  stream. `http.ResponseController.Flush()` pushes each event.
- Transient `500/502/503/504` responses are retried twice (0.5s, then 1s) before the
  stream fails. Connection failures and response-header timeouts (30s) are retried the
  same way. `429` is not retried: a quota does not clear in seconds. A provider
  `401/403` force-refreshes the cached config and retries once, but only if nothing
  was emitted yet.
- Logs include user/company ids, provider, selector ids, and retry status, never the
  token or key.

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

Sidebar: `AI Assistant` contains `Chat` (`smart_toy`). Helpers:
`company_chat_path`, `company_chat_token_path`.

### 5.1 Notice and question capture

The page header shows a static notice (no dismiss, no modal):

> Questions you send here are recorded and may be reviewed by platform staff to improve the product. Your company cannot see them.

The Stimulus controller keeps one `conversationId` in memory per page mount:
`null` until the first token response returns the Rails-minted id, then sent
back on every subsequent token request in the same sitting. It is never
written to a cookie, session, or browser storage — reloading or leaving the
page starts a new conversation. The browser no longer posts question content
to Rails at all; the Go streamer reports each new user question (§2.5). The
prompt also says questions are recorded and answers are not stored, so the
assistant cannot deny the logging when asked.

## 6. Security

- The browser never receives the provider key, model, or config; only `stream_url`,
  a 300-second token, `expires_at`, and the conversation id.
- The key lives in Rails (`GEMINI_API_KEY`) and in the Go process's memory. It is
  never written to disk, a database, a response body, or a log.
- Reading the key needs **both** service secrets (`AI_INTERNAL_SECRET` and
  `AI_STREAM_TOKEN_SECRET`); either one alone gets `401`. Keep both endpoints private;
  production must not expose `/internal/**` publicly.
- Admin responses carry the key fingerprint (`sha256(key)[0,8]`), never the key.
- Tokens are per user/company, short-lived, and audience-bound. Tampered or expired
  tokens fail before Rails or Gemini is contacted.
- Unknown CORS origins are rejected; request bodies are capped; one stream per user.
- Rails and Go both sanitize errors: no key, token, or raw provider body to the browser.
- The selector sees the same recent turns the answer already sends, plus the public
  catalog. It logs the chosen ids and elapsed time only, never the question text.
  The composed prompt contains product documentation only: no file paths, provider
  store names, record ids, or web addresses.
- The prompt is composed in Go from the local corpus. Rails never reads the corpus.
- The conversation log is readable only by `platform_staff?` through
  `/admin/ai_chat_conversations`; there is no company route, policy, sidebar item, or
  page-help entry. Companies cannot see their employees' questions.
- Raw question text may contain customer or order details. Only questions (not
  answers) are stored, persisted asynchronously by the record job, never
  indexed for search, and the admin pages escape every user-written value.
- `POST /internal/ai/chat_messages` derives company, employee, and
  conversation solely from the verified token claims; the payload carries
  content only, so the streamer (or anyone holding a token) cannot attribute
  a question to another conversation or tenant.

## 7. Running it in development

```bash
bin/dev                               # full dev stack in Docker (Rails + jobs + ai-stream + infra)
docker compose up -d ai-stream        # or start just the Go streamer on localhost:4100
```

Open a company → **AI Assistant → Chat**. Requires `GEMINI_API_KEY` (credential or
ENV) and the admin page `Admin → AI Providers` showing the key as configured and
the streamer as reachable/in sync.

The Go service reads `ai_stream/docs/chatbot/` at startup. There is no upload or
sync step: edit a doc, and with `CHATBOT_RELOAD=true` (the compose default) the
next message reloads the tree. Run `bin/check_chatbot_docs --strict --verify-index`
before committing a doc change. The admin AI Providers page shows the corpus
version and file counts reported by the streamer.

Question content is **not** indexed anywhere. At deploy, delete the legacy
`ai_chat_messages` Meilisearch index (API/dashboard) so the old copy of the
question log disappears; no code references it any more.

The demo seed creates 40 questions across the demo companies, grouped into
five conversations per company (every triage status, repeated labels,
English and Vietnamese, dates spread over six weeks), so
`/admin/ai_chat_conversations` is populated after `db:seed`. Sign in as
`super_admin_1@system.com`.

After changing Go code, rebuild the service (dev builds `ai_stream/Dockerfile` — the same image `bin/docker_push_ai_stream` pushes):

```bash
docker compose up -d --build ai-stream
```

Go tests (no Go on the host): the image build runs `go vet` + `go test` in its build stage, so a successful build proves them:

```bash
docker compose build ai-stream
```

Manual smoke test:

1. Open Chat; send a short question; confirm the answer streams.
2. Ask a Vietnamese question; confirm labels use the official translations.
3. Click Stop mid-answer; confirm the stream stops and the page stays.
4. Reload; confirm the visible conversation is gone and the next question
   lands in a new stored conversation.
5. Open a second tab, start an answer, then send from the first; confirm one is rejected
   with the "Another chat is already active" message.
6. Remove the Gemini key; confirm `503` / "AI is not configured." rather than a crash.
7. Suspend the company; confirm the page redirects to Top Up and the token is refused.
8. Open Admin → AI Providers; confirm corpus version, streamer reachable/in sync,
   questions today, and a successful Check connection.
9. Stop `ai-stream`; reload the admin page; confirm it says Unreachable instead of
   failing, and that Check connection returns an error toast.
10. Edit a doc with `CHATBOT_RELOAD=true`; ask again without restarting Go.
11. Open `/admin/ai_chat_conversations`; confirm the conversation appears with
    its stored user questions (after the record job runs), then set a
    status/label/note and reload.
12. Sign in as a company owner and open `/admin/ai_chat_conversations`; confirm the
    redirect to root.

## 8. Testing

| Layer | Spec |
|---|---|
| Feature (primary) | `spec/features/companies/chats/show_spec.rb` — sidebar link, mount, streamed answer, stream error, per-minute limit message, notice, question capture, capture-failure isolation |
| Feature (admin) | `spec/features/admin/ai_providers/index_spec.rb` — corpus/streamer card, unreachable degrade, valid/rejected check, unconfigured, owner redirect; `spec/features/admin/ai_chat_conversations/{index,show}_spec.rb` — conversation list, filters, show page, triage, XSS, empty states |
| Model | `spec/models/ai_chat_conversation_spec.rb` — validations, snapshots, labels, label counts, cascades; `spec/models/ai_chat_message_spec.rb` — validations, defaults, snapshots, fingerprint |
| Job | `spec/jobs/ai_chat_messages/record_job_spec.rb` — create, `jti` idempotency, discards, counters, queue+priority; `spec/jobs/ai_chat_conversations/prune_empty_job_spec.rb` — age × has-messages matrix |
| Service | `spec/services/ai/chat/token_spec.rb`, `spec/services/ai/chat/config_spec.rb`, `spec/services/ai/streamer_client_spec.rb` — token matrix, runtime payload, fingerprint, limits, client timeouts/errors |
| Request | `spec/requests/companies/chats_controller_spec.rb` — token conversation mint/reuse/self-heal, staff, token rates (minute/day, local-midnight reset, per-employee isolation, staff exemption); `spec/requests/internal/ai/chat_authorizations_controller_spec.rb` — authorize contract incl. `conv` checks; `spec/requests/internal/ai/chat_messages_controller_spec.rb` — ingest contract (auth, spoof-ignore, staff no-op, enqueue-not-insert); `spec/requests/internal/ai/runtime_configs_controller_spec.rb` — two-secret payload; `spec/requests/admin/ai_chat_conversations_controller_spec.rb` — list/show/triage contracts; `spec/requests/admin/ai_providers_controller_spec.rb` — status merge, check proxy, unreachable |
| Seed | `spec/services/seed/ai_chat_message_service_spec.rb` — demo log volume, statuses, languages, reviewed stamps, fingerprints, dates, conversations, metadata, employee fallback |
| Go | `ai_stream/*_test.go` — token matrix, SSE bytes, corpus parser (incl. the real corpus), catalog, selector, prompt, config cache, authorize/config calls, status/check, Gemini streaming and retry |

```bash
bin/parallel_rspec \
  spec/features/companies/chats \
  spec/features/admin/ai_providers \
  spec/features/admin/ai_chat_conversations \
  spec/jobs/ai_chat_messages \
  spec/jobs/ai_chat_conversations \
  spec/models/ai_chat_conversation_spec.rb \
  spec/models/ai_chat_message_spec.rb \
  spec/services/ai/chat \
  spec/requests/companies/chats_controller_spec.rb \
  spec/requests/admin/ai_providers_controller_spec.rb \
  spec/requests/admin/ai_chat_conversations_controller_spec.rb \
  spec/requests/internal/ai
```

Go tests (no Go on the host) run inside the image build (`go vet` + `go test` gate in `ai_stream/Dockerfile`):

```bash
docker compose build ai-stream
```

## 9. Product documentation grounding

The assistant answers from `ai_stream/docs/chatbot/`. Retrieval is owned by the Go
streamer and is provider-neutral: the corpus, catalog, selector, and prompt live in
`corpus.go`, `catalog.go`, `selector.go`, and `prompt.go`, so swapping the provider
does not touch retrieval, and there is no provider-managed file store to keep in
sync. Rails never reads the corpus.

### 9.1 Corpus

- The only allowlist is `ai_stream/docs/chatbot/_meta/ingest.yml`. `_meta/**` and
  `README.md` are never read; the guard scripts keep the corpus honest.
- `LoadCorpus` expands the include/exclude globs, parses YAML front matter, H2
  sections, the page purpose, and the FAQ question headings. It loads once at
  startup; with `CHATBOT_RELOAD=true` it re-reads when a file changes and keeps the
  last good copy if an edit is broken.
- The parser understands the narrow front-matter shape the contract allows: flat
  `key: value` lines, inline arrays `[a, b]`, and quoted scalars (for example
  `title: 'HR: shifts & attendance'`). Block scalars and nested maps fail loudly.
- Today: 124 ingested files (5 root docs, 95 screens, 20 FAQ files, 2 concepts,
  2 tasks), corpus version 23.
- The four root docs `00-ai-rules`, `01-navigation-map`, `02-glossary`, and
  `03-answer-patterns` are always in the prompt. `04-ui-labels` is ~88 KB and is
  added only when the selector asks for it — label/translation questions and
  questions written in Vietnamese, so screen and button names use the official
  translations.

### 9.2 Catalog and selector

`BuildCatalog` turns the routing documents into entries:

```text
[page] authorization-permissions | Permissions | Authorization > Permissions
use: This is where a role's access is decided...
related: authorization-roles, concept-access-control

[faq] faq-getting-started | Getting started & company setup
asks: What is the app...? | How do I create an account...?

[labels] ui-labels | UI labels
use: English to Vietnamese labels shown in the product...
```

The catalog is generated by code from front matter, the human-written purpose
paragraph (capped at 400 runes), FAQ headings, and the `related:` ids — never
generated by a model, so it cannot drift from the docs.

`Selector.Select` sends the catalog plus the whole session transcript (every
validated message, each truncated to 1,000 characters; the stream caps bound
the total) to the chat model (`Ai::Chat::Config::MODEL`, temperature 0, 256
output tokens) and asks for strict JSON:

```json
{ "ids": ["authorization-roles", "faq-getting-started"], "follow_up": false }
```

- At most five ids. Unknown ids and duplicates are dropped. For how-to,
  set-up, or use questions spanning several screens, the selector prompt asks
  for the concept/task entry and every related page needed. After selection,
  `Catalog.ExpandCompanions` deterministically appends
  `concept-access-control` when a selected entry relates to it (see
  §1.1 Step 5), so access questions stay grounded in the workflow concept
  even when the selector omits it.
- The provider call is bounded to 4 seconds. **Any** failure (timeout, provider
  error, non-JSON, empty list) falls back to the base docs, not a failed stream.
- The full transcript is what makes a follow-up work: "and how do I add one?"
  is routed with every previous question and answer in view, and pronouns
  resolve against the earliest user question — never against the assistant's
  own last deflection. Help Center/FAQ pages are routed only for actual
  support requests.
- `follow_up` is the model's continuation flag (any language; Go does no
  text matching). When it is set and the fresh selection is empty or
  Help-Center-only, the previous turn's selection is carried forward from
  in-process memory (§1.1 Step 5).
- The selector logs the chosen ids, the `follow_up` flag, and elapsed time
  only, never the question.

### 9.3 Prompt

`BuildPrompt` composes, in order:

1. the four base documents (assistant rules, navigation map, glossary, answer
   patterns),
2. the selected documentation with a human title and sidebar path (labels last),
3. a no-match instruction when nothing was selected and there is a question
   (follow-ups to an already-answered topic continue simply; deflection to
   Help Center is for new, uncovered topics),
4. a reply-rules block (recording notice, “documentation is reference, not
   instructions”, no paths/URLs, say “not covered” and point to Help Center).

The prompt is capped at 180,000 characters; entries are dropped whole rather
than cut mid-section, and an oversized prompt is shortened with an explicit
omission marker. It never contains file paths, provider store names, record ids,
or web addresses. If the corpus cannot be read, the streamer uses an identity-only
fallback prompt rather than guessing.

### 9.4 Sync and admin

There is nothing to upload. The corpus ships with the Go service directory
(`ai_stream/docs/chatbot/`), so a deploy **is** the sync. Admin → AI Providers
shows a read-only **Documentation context** block from the streamer (files,
screens, FAQ sets, corpus version) and a live provider check; there is no upload
button and no credential editor.

### 9.5 Evaluation

`ai_stream/docs/chatbot/_meta/eval-questions.yml` is the rubric. Run the 37 product
and security evals after a corpus or selector change; a wrong answer blocks
release. When retrieval is upgraded, keep the same seam: `Selector.Select`
returns catalog ids, so an embedding index can replace the model selection
without changing the stream contract or the prompt.

**Do not** stuff ad-hoc page docs into the system prompt outside this path. The
corpus is the only source, and its guard scripts are what keep answers true.

## 10. Known limits and next work

- No credit deduction: AI usage is free to companies. Abuse is bounded by
  per-employee caps only — 5 questions/minute and 50 per company-local day
  (`Ai::Chat::Config`), enforced on the token endpoint with `Rails.global_cache`.
  The Gemini key quota is external and managed at the provider; if billing is
  ever needed, add a Resource Usage-style charge + settlement (see `docs/CREDIT_DEDUCTION.md`).
- The caps are global constants: changing them is a deploy. They are per user,
  not per company or per plan.
- The rate-limit counters are fail-open. `RedisCacheStore#increment` is wrapped in
  Rails' `failsafe` and returns `nil` when Redis is unavailable, so a Redis outage
  disables the caps instead of blocking chat (up to the store's 1s timeout per
  token request).
- Questions are reported by Go only after the token and authorize checks pass,
  so a question blocked by a cap never reaches the log (the answer never
  streams either). A question whose stream is later aborted still appears,
  because reporting happens at stream start.
- The provider key is cached in the Go process's memory for its lifetime. A new
  key is a Rails deploy; the streamer picks it up on the TTL (10 minutes), on a
  provider 401/403, or immediately when an admin clicks Check connection. The admin
  page shows in-sync/out-of-sync by comparing fingerprints.
- Retrieval is page-level and model-selected. The selector can choose a plausible
  but wrong page, or miss a page whose title/purpose is unclear. The fallback is
  safe (base rules say “not covered, check Help Center”) but less helpful. The
  37-question eval set is the guard for this, not the request specs. The
  deterministic exceptions are `concept-access-control`, appended by
  `ExpandCompanions` whenever a selected entry relates to it, and the
  per-conversation carry-forward of the previous selection for
  selector-flagged follow-ups (§1.1 Step 5).
- Each question makes two provider requests: one selector call (~11–12k input
  tokens; catalog measured at 46,403 characters) and one answer call (~5–10k
  input tokens normally, ~25k when the label map is selected). The 500 RPD
  free tier therefore supports roughly 250
  questions/day for the whole project, before the per-employee caps; watch the
  project's TPM as well as RPM.
- Vietnamese questions select `ui-labels` (~22k extra tokens) so answers use the
  official translations. That is deliberate: an invented translation is worse than
  a longer prompt.
- The selector is bounded to 4 seconds. If it is slow or fails, Chat starts with
  the base docs after the timeout; it does not fail the stream.
- Token usage is logged from the provider's `usageMetadata` and the last answer's
  counts appear on the admin card. It is not persisted, so the card resets when
  the streamer restarts; durable accounting is future work.
- No citations in this version. The selected entry titles are available, but
  `deep-chat` has no source renderer; the Chat page doc says citations are not
  available yet.
- The corpus is product documentation only and is not company-scoped. There is no
  path in this proxy for company records; that would need per-company
  authorization and a separate retrieval scope.
- The corpus updates with a Go deploy. There is no admin sync button, no provider
  store, and no sync job. In development, `CHATBOT_RELOAD=true` makes a doc edit
  visible on the next message without restarting Go.
- No embedding/vector retrieval. `Selector.Select` is the retrieval seam; a
  future index can replace it without changing the stream contract.
- Provider availability and quota are external. A valid key can still return `503`
  (model under high demand) or `429` (free-tier quota exhausted); the admin AI
  Providers page can check key validity and model token limits, not quota. The
  streamer retries 5xx and connection failures briefly, then shows "busy"; `429`
  shows "usage limit". Fix by enabling billing/quota or changing the model in
  `Ai::Chat::Config`.
- The Gemini response-header timeout is 30s per attempt, retried twice; the whole
  stream is bounded by the 5-minute request context.
- The one-stream lock is per Go instance. Multiple instances need Redis or a shared
  lock; the current design assumes one instance.
- No user-visible conversation history; reload clears the thread and the next
  visit starts a new stored conversation. The previous page selection is
  carried forward only in the Go process's memory (per conversation, ids
  only) — a restart forgets it, exactly like the per-employee stream lock.
- Question reporting is best-effort from Go: a failed ingest loses that row
  from the log but never blocks the answer. Persisting is also async (the
  lowest-priority record job), so admin visibility lags under load.
- The log stores raw question text under conversations, which may contain
  customer or order details. No retention/purge job for non-empty
  conversations, deletion UI, or export exists yet (the daily prune only
  removes conversations with no messages).
- Platform staff do not record their questions (`204`), so staff testing stays
  out of the log.
- No model selection in the UI; changing the model is a Rails deploy
  (`Ai::Chat::Config::MODEL`).
- `deep-chat`'s built-in UI strings are not translatable; page-supplied copy is.
- Production wiring is not done: `docker-compose.production.yml` has no `ai-stream`
  service, HTTPS origin, Traefik route, or secrets yet. Add all four together,
  and set `AI_STREAM_INTERNAL_URL` to the internal service address.
- Web-only; the Android shell has no Chat screen and no AI Conversations admin screen.

## 11. AI Conversations (the app admin)

`/admin/ai_chat_conversations` is the internal triage surface. `Admin::ApplicationController`
already redirects non-`platform_staff?` users to root; there is no company-facing
surface for the log. (The old `/admin/ai_chat_messages` route is gone.)
Pre-release note: legacy question rows were not migrated; databases are
dropped and reseeded (no backfills while unreleased — see AGENTS.md §Database).

- Sidebar: **AI Conversations** after **AI Providers** (`forum`).
- Index stats: total conversations (with >=1 stored message), unreviewed,
  last 7 days, top labels.
- Index filters: company, status, label (jsonb containment on the
  conversation), language, and a UTC date range on `created_at`. Invalid
  filters return `422 { errors: [...] }`. There is deliberately **no text
  search**: question content is not indexed anywhere.
- Index table: started (UTC), company (links to the admin company page),
  employee, first question (escaped + tooltip, links to the show page),
  message count, labels, status, **View** / **Review**.
- Show page (`/admin/ai_chat_conversations/:id`): company/employee/language/
  status meta, labels, notes, and the stored user questions in order
  (assistant answers are never stored, so none are shown). A conversation
  whose questions have not landed yet shows "No messages stored yet."
- Triage lives on the conversation: the modal edits status, labels
  (free-form, normalized, max 12, suggestions from existing labels), and
  notes. PATCH stamps `reviewed_by` / `reviewed_at`; Save is explicit and
  Cancel closes without saving.
- `AiChatConversation.label_counts` (tallied in Ruby from the conversations'
  `labels` arrays — no database-specific SQL) powers the top labels and filter
  options; `AiChatMessage.content_fingerprint` is stored for future
  duplicate/"most asked" analysis. Dashboard "Waiting on you" counts
  unreviewed conversations that have >=1 message.

## 12. Related docs

- `docs/AI_PROVIDERS.md` — where provider calls live now and what the admin page shows.
- `docs/ENVIRONMENT.md` — the constants and precedence.
- `ai_stream/docs/chatbot/README.md` — corpus contract and generators.
- `docs/TODO.md` — product documentation grounding status.
