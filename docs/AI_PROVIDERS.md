# Third-party AI providers

One plain service per AI cloud. A feature names the service it uses at the call
site — there is **no registry, no factory, and no default provider**. Gemini is
the first adapter; another cloud for another job is a second file, not a config
switch that silently changes every caller.

```ruby
Ai::GeminiService.call(
  messages: [
    { role: "user", content: "Summarize yesterday's orders." }
  ],
  system: "You are Skyceer's operations assistant. Be brief."
)

Ai::GeminiService.mine
```

## 1. Files

| File | Responsibility |
|---|---|
| `app/services/ai/base_service.rb` | Shared contract: key resolution, `#call`/`#mine`, fingerprint, Faraday connection, timeouts, error mapping, key redaction |
| `app/services/ai/gemini_service.rb` | Gemini mapping: `generateContent`, roles, system instruction, usage, `/models` pagination |
| `app/services/ai/chat/config.rb` | Chat provider/model/prompt selection and the internal config payload |
| `app/services/ai/chat/token.rb` | Short-lived HMAC token for the Go chat streamer |
| `app/services/chatbot/{corpus,catalog,selector,prompt}.rb` | Local documentation corpus, routing catalog, per-question selector, prompt builder (no provider state) |
| `app/services/ai/error.rb` | `Ai::Error` with `provider`, `code`, `status` |
| `app/controllers/admin/ai_providers_controller.rb` | Read-only status page backend; provider list is hardcoded to `[Ai::GeminiService]` |
| `app/javascript/controllers/admin/ai_providers/index_controller.js` | Status cards, explicit "Check connection", model list |

## 2. Configuration

Declared once in `config/initializers/constants.rb`:

| Constant | Resolution | Default |
|---|---|---|
| `GEMINI_API_KEY` | `ENV["GEMINI_API_KEY"]` → `Rails.application.credentials.gemini_api_key` | credential `gemini_api_key` (nil when absent) |
| `GEMINI_API_BASE_URL` | `ENV["GEMINI_API_BASE_URL"]` → credential `gemini_api_base_url` → default | `https://generativelanguage.googleapis.com/v1beta` |

A nil key is a valid **not configured** state. It never crashes boot; `#mine`
reports it and the admin page explains what to set. Gemini is the one secret
whose default is the credential itself, so `IS_LOCAL=true` still finds the key
(ENV stays ignored in local mode). See `docs/ENVIRONMENT.md`.

## 3. Contract

### `#call`

```ruby
Ai::GeminiService.call(
  messages: [{ role: "user", content: "Hello" }],
  system: nil,              # system instruction, separate from messages
  model: nil,               # defaults to Ai::GeminiService::DEFAULT_MODEL
  temperature: nil,
  max_output_tokens: nil
)
```

- `messages` roles: `user`, `assistant`, `model`. `system` is **not** a message
  role; use the keyword.
- Returns:

```ruby
{
  provider: :gemini,
  model: "gemini-4-hydrogen",
  text: "Hello!",
  finish_reason: "STOP",
  usage: { input_tokens: 12, output_tokens: 7, total_tokens: 19 }
}
```

- Raises `Ai::Error` on failure. Callers branch on `error.code`
  (`:not_configured`, `:unauthorized`, `:rate_limited`, `:invalid_request`,
  `:not_found`, `:blocked`, `:empty_response`, `:invalid_response`,
  `:connection_failed`, `:request_failed`) and can inspect `error.status`.
- Provider error messages are sanitized; the API key never appears in an error.

### `#mine`

The account/key check. It never raises for provider or network errors — a
rejected key is data, not an exception.

```ruby
{
  key: :gemini,
  label: "Gemini",
  configured: true,
  valid: true,                       # nil when not configured, false when rejected
  key_fingerprint: "47b051e1",       # SHA256 prefix, never the key
  default_model: "gemini-4-hydrogen",
  default_model_available: true,
  base_url: "https://generativelanguage.googleapis.com/v1beta",
  checked_at: Time.current,
  models: [
    { id: "gemini-4-hydrogen", name: "Gemini 4 Hydrogen",
      input_token_limit: 1_048_576, output_token_limit: 65_536,
      supported_methods: ["generateContent"] }
  ],
  message: nil                       # provider error text when valid is false
}
```

`#mine` performs one `GET /models` (paginated, filtered to
`generateContent`). `#configured?` and `#key_fingerprint` are cheap and do no
network I/O.

**Limit:** a Gemini API key cannot report quota, billing, or account identity.
`#mine` honestly stops at key validity and the model list.

## 4. Admin page

`Admin → AI Providers` (`/admin/ai_providers`) is read-only by design: credentials
own the key, so there is no key input. The page shows configured/fingerprint,
default model, endpoint, and an explicit **Check connection** button. The button
is disabled when no key is configured. A completed check is HTTP 200 even when
the key is rejected; the payload carries `valid` and `message`. Unknown providers
return 404 `{ errors: [...] }`.

The Gemini card also shows a read-only **Documentation context** block: ingested
files, documented screens, FAQ sets, and the corpus version. Chat derives this from
`ai_stream/docs/chatbot/` at request time, so there is no upload button and nothing to sync.
See `docs/AI_CHAT.md` §9.

## 5. Adding a provider

1. Add the key/base URL constants with `resolve_env` in
   `config/initializers/constants.rb` (ENV > credential > default).
2. Create `app/services/ai/<name>_service.rb`:

```ruby
module Ai
  class OpenaiService < BaseService
    DEFAULT_MODEL = "..."

    class << self
      def provider_key = :openai
      def label = "OpenAI"
      def default_model = DEFAULT_MODEL
      def default_api_key = OPENAI_API_KEY
      def base_url = OPENAI_API_BASE_URL
    end

    def call(messages:, system: nil, model: nil, temperature: nil, max_output_tokens: nil)
      # map to the provider's request, parse the response, return the base shape
    end

    private

    def models
      # normalized array for #mine
    end
  end
end
```

3. Add it to `Admin::AiProvidersController#provider_classes` if the page should
   show it. That hardcoded list is the only registration point.
4. Add the constants to `docs/ENVIRONMENT.md` and
   `spec/initializers/environment_configuration_spec.rb`.
5. Add a `:webmock` service spec (request body, response normalization, error
   codes, no key leak) and extend the admin request/feature specs if the new
   provider has distinct UI behavior.
6. Run `bin/check_env`.

Callers in other features keep naming their cloud explicitly:

```ruby
Ai::OpenaiService.call(messages: [...])  # a different feature, a different cloud
```

## 6. Testing

WebMock is scoped to examples tagged `:webmock` (see `spec/webmock_helper.rb`);
it is not enabled globally because Meilisearch and the mock API use real localhost
HTTP in tests. Examples:

```ruby
stub_request(:get, "#{GEMINI_API_BASE_URL}/models")
  .with(query: { "pageSize" => "1000" }, headers: { "X-Goog-Api-Key" => "test-key" })
  .to_return(status: 200, body: { models: [] }.to_json)
```

Specs:

- `spec/services/ai/gemini_service_spec.rb` — request mapping, response
  normalization, pagination, every error branch, key redaction.
- `spec/requests/admin/ai_providers_controller_spec.rb` — index payload (no key,
  no network), check success/rejected, unknown provider, non-admin redirect.
- `spec/features/admin/ai_providers/index_spec.rb` — empty state, successful
  check, rejected key, admin gate.

Run:

```bash
IS_LOCAL=true bundle exec parallel_rspec -n 14 spec/services/ai/gemini_service_spec.rb
IS_LOCAL=true bundle exec parallel_rspec -n 14 spec/requests/admin/ai_providers_controller_spec.rb
IS_LOCAL=true bundle exec parallel_rspec -n 14 spec/features/admin/ai_providers/index_spec.rb
```

## 7. Operational notes

- Models churn quickly. The admin check answers "does this key actually offer the
  default model?" without a deploy; `model:` overrides it per call.
- The admin check is synchronous (one provider request, 30s read timeout). If it
  ever needs to be long-running, move it to a job and poll — do not raise the
  timeout on the web request.
- One key per provider, resolved from constants. Per-company keys are not
  supported yet; add them by resolving the key before `new` and passing
  `api_key:` — the base already accepts an override.

## 8. Streaming chat consumer

`AI Assistant → Chat` does not use `#call` for the answer. The Go service in
`ai_stream/` calls Gemini's `streamGenerateContent` directly, but it receives the key,
model, base URL, prompt, and limits from Rails on the internal
`POST /internal/ai/chat_config` call. The request body carries the conversation; Rails
uses it to compose the documentation prompt (`Chatbot::Prompt`) for that question.
Rails is still the only owner of the credential; the Go service holds it only for one
stream.

- `Ai::GeminiService.new(read_timeout: ...)` is used for the non-streaming catalog
  selector (`Chatbot::Selector`). It is a normal `#call` with the chat model, not a
  second streaming path. Go still streams the answer.
- Provider choice lives in `Ai::Chat::Config` (currently Gemini, model
  `gemini-3.5-flash-lite`). That constant is deliberately separate from
  `Ai::GeminiService::DEFAULT_MODEL`; the chat model has its own free-tier headroom.
- Changing the chat model is a Rails change, not a browser setting.
- Adding a second streaming provider means a new adapter in `ai_stream/` plus a
  branch in `Ai::Chat::Config`; the browser contract and the documentation prompt do
  not change.
- There is **no Gemini File Search store** and no provider-managed corpus. The
  corpus is read from `ai_stream/docs/chatbot/` in Rails and travels only as part of the
  system prompt, so a provider swap does not require re-indexing documentation.

Full architecture, security rules, and the retrieval design: `docs/AI_CHAT.md` §9.
