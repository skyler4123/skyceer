# AI Assistant (in-product chat)

The first in-product caller of a third-party AI provider. Clicking **AI Assistant → Chat**
opens a conversation page; the employee asks a question and Skyceer proxies it to Gemini.
There is no company context, no tool calling, and no saved history yet.

- Page: `GET /companies/:company_id/ai_assistant`
- Endpoint: `POST /companies/:company_id/ai_assistant.json`
- Provider adapter: `Ai::GeminiService` (see `docs/AI_PROVIDERS.md`)

## 1. Files

| File | Responsibility |
|---|---|
| `app/controllers/companies/ai_assistants_controller.rb` | Shell (`show`), validation, provider call, error mapping (`create`) |
| `app/policies/companies/ai_assistants_policy.rb` | `show?` / `create?` for any company employee |
| `app/javascript/controllers/companies/ai_assistants/show_controller.js` | Chat UI, in-memory transcript, markdown rendering, retry |
| `app/javascript/controllers/companies/sidebar_items.js` | `AI Assistant → Chat` entry |
| `app/javascript/controllers/helpers/url_helpers.js` | `company_ai_assistant_path` |
| `spec/features/companies/ai_assistants/show_spec.rb` | User-facing proof |
| `spec/requests/companies/ai_assistants_controller_spec.rb` | Contract, limits, error mapping, tenancy |
| `spec/policies/companies/ai_assistants_policy_spec.rb` | Permission proof |

## 2. Request and response

Request:

```json
{ "messages": [{ "role": "user", "content": "How do I start?" }] }
```

Success (`200`):

```json
{ "message": { "role": "assistant", "content": "…" } }
```

Failure (`{ "errors": ["…"] }`):

| Situation | Provider code | HTTP | User message |
|---|---|---|---|
| No key configured | `not_configured` | 503 | The AI assistant is not configured. Ask an administrator to add the Gemini API key. |
| Quota/rate limit | `rate_limited` | 429 | The AI assistant is busy right now. Please try again in a moment. |
| Safety block | `blocked` | 422 | That message could not be answered. Try rephrasing it. |
| Bad provider request | `invalid_message` / `invalid_request` | 422 | That message could not be sent. Try rephrasing it. |
| Rejected key, network, empty answer, anything else | — | 502 | The AI assistant could not answer. Please try again. |

Provider error text is logged with `Rails.logger.warn` after the adapter sanitizes the key.
It is never rendered. An unexpected adapter exception is logged with `Rails.logger.error` and
returns the same 502 `{ errors: [...] }` contract, so the frontend never sees an HTML error page.

## 3. Validation

`Companies::AiAssistantsController#normalized_messages`:

- `messages` must be a non-empty array.
- Roles are limited to `user` and `assistant`; a client-supplied `system` role is rejected.
- The last message must be from the user.
- Each `content` must be a non-blank string. A **user** message is capped at 4,000
  characters; a replayed **assistant** answer is capped at 20,000 characters (answers are
  regularly longer than the input cap).
- Only the last 20 messages are forwarded to Gemini. If trimming leaves an assistant answer
  first, it is dropped as well, so the forwarded history always starts with the user.
- Content is stripped before sending.

Invalid input returns `422` with `{ errors: [...] }`; nothing reaches the provider.

## 4. Security

**No ephemeral token.** Gemini ephemeral tokens only work with the Live API (WebSocket), not
`generateContent`. The browser never talks to Gemini; it talks to this endpoint, and the server
holds `GEMINI_API_KEY`. The page is session-authenticated and `fetchJson` sends the CSRF token.
A scoped short-lived token becomes useful when a non-cookie client (the Android app) calls this
endpoint; add it then.

- Any employee of the company may use the page (`show?` and `create?` are `true`).
- Suspended companies are blocked by `Companies::SuspendedCompanyConcern`.
- Users from another company have no `Employee` record for this company and are rejected by
  `Companies::Authorizable`.
- The provider key fingerprint is never returned by this endpoint.

## 5. UI behavior

- Empty state: **Start a conversation**, a short explanation, and three example prompts.
- A prompt chip fills the composer; it never sends on click.
- Enter sends; Shift+Enter adds a line; `event.isComposing` protects Vietnamese IME input.
- While the provider works, **Thinking…** is shown and the send button is disabled.
- Assistant text is rendered as markdown through `marked` + `DOMPurify`; user text is escaped.
- A failure shows a persistent inline bubble with **Retry** plus a toast with the server message.
- **New chat** clears the transcript. Refresh also clears it: nothing is persisted.
- All strings go through `translate()`; Vietnamese entries live in `dictionary.js`.

## 6. Configuration

`GEMINI_API_KEY` is resolved in `config/initializers/constants.rb` (ENV → credential → nil).
In development, `IS_LOCAL=true` still uses the `:gemini_api_key` credential so the page works
locally. Under `RAILS_ENV=test` the flag pins the key to nil, so specs stub it with
`stub_const("GEMINI_API_KEY", ...)`. A nil key is a valid "not configured" state: the page still
renders and `POST` returns 503.

## 7. Tests

```bash
IS_LOCAL=true bundle exec parallel_rspec -n 14 spec/features/companies/ai_assistants/show_spec.rb
IS_LOCAL=true bundle exec parallel_rspec -n 14 spec/features/companies/layouts/sidebar_spec.rb
IS_LOCAL=true bundle exec parallel_rspec -n 14 spec/requests/companies/ai_assistants_controller_spec.rb
IS_LOCAL=true bundle exec parallel_rspec -n 14 spec/policies/companies/ai_assistants_policy_spec.rb
```

The feature spec covers sidebar navigation, the empty state, a stubbed answer, HTML sanitization,
the rate-limit bubble + retry, New chat, and Vietnamese labels.

## 8. Out of scope / next

- Streaming responses.
- Saved conversations and multiple threads.
- Skyceer/company data in the prompt, tools, or actions.
- Model selection.
- Credit metering and per-employee rate limits.
- A scoped short-lived token for the mobile client.
- A `/mobile/*` page.
