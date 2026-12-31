# AI Chat follow-ups: longer, more accurate answers — Implementation Plan

> Self-contained plan built from `docs/PLAN_TEMPLATE.md` against `dev` @ `c8e7649e`
> (2026-12-31). A fresh coding session must be able to execute it without chat history.
> When coding starts, copy/update this into the repo plan location if the team wants it
> tracked (`docs/AI_CHAT_FOLLOWUP_CONTEXT_PLAN.md` was the earlier discarded attempt —
> do not resurrect its marker-list design; see Locked decisions).

---

## 1. Goal

In **AI Assistant → Chat**, follow-up messages ("they confuse me", "tell me more
about it") must continue the earlier topic with a fuller, grounded explanation
instead of deflecting to Help Center. Longer only where the user asks to explain;
more accurate everywhere (right topic, right pages, no deflection cascade).

### Evidence (2026-12-30 live session + ai-stream logs)

| Turn | User | Log evidence | Assistant answer |
|---|---|---|---|
| 1 | "how Permission work? I want to know" | `messages=1`, selector: permissions, concept, policies, roles, ui-labels | Good, grounded (~140 words) |
| 2 | "we have too much context about Permission, Role, Policy and Employee. They confuse me now!" | `messages=3`, selector: **concept-access-control first** (+roles/permissions/policies/faq) | Empathy + "open System → Help Center" ❌ |
| 3 | "can you tell me more about it" | `messages=5`, selector: **system-help-center, system-faq** | "I do not have that information…" ❌ |

Proven facts: history **is** stacked end-to-end (FE `requestMessages` → Go `validMessages` → `geminiBody` sends every message); turn-2 prompt contained the concept doc (~40 KB ≪ 180 KB prompt cap, nothing dropped); turn 3's original question had fallen out of the selector's 4-message window and its own deflection was the strongest remaining topical signal.

## 2. Locked decisions

| Decision | Choice |
|---|---|
| Session model | **Stateless streamer.** Browser resends in-page history; reload starts a new stored conversation (merged PRs) but answers are never stored. Carry-forward (below) is Go process memory only. |
| Caps | **Untouched.** FE `requestBodyLimits` 20 msgs / 20,000 chars (`show_controller.js:93`); Go 40 / 20,000 / 64 KB (`main.go:65-67`); `MAX_OUTPUT_TOKENS = 2_048` (`config.rb:23`, ≈1,500 words — turn-1 answer used <10%). Short answers come from prompt patterns, not caps. |
| Selector context | **All session messages** (bounded by the caps above), each truncated to **1,000 chars**. No count window. |
| Follow-up detection | **No hardcoded word lists in any language** (rejected: EN/VI marker lists break for the planned >10 languages). The selector model returns a `follow_up` boolean in its existing JSON call; Go logic is purely structural (ids + conversation shape). |
| Carry-forward | In-memory `map[key][]string` of catalog ids only, key = `conversation_id` (fallback employee id for staff/legacy tokens). Lost on restart; per-instance (same known limit as the stream lock). |
| Tests | **Mock-only. No real Gemini key in specs/CI**, ever. Rails: `TestOnly` seam + WebMock. Go: `httptest` fakes. Live-model check is a manual dev replay, not a test. |
| Personal data (`docs/PERSONAL_DATA_PROTECTION.md` read) | No new purpose/recipient/retention: Gemini is the existing §4.3 sub-processor; the answer call already receives full history, so ≤8→all-messages (each ≤1,000 chars, session ≤20k chars) to the selector adds no new exposure category. Carry-forward stores doc ids keyed by conversation id — no message content, RAM only. Questions already stored under `AiChatConversation` by merged PRs (existing §10 limits). No sensitive-data, consent, or erasure change → no STOP-gate item. |

## 3. Current state

### 3.1 Files

| File | Current role |
|---|---|
| `app/javascript/controllers/companies/chats/show_controller.js` | deep-chat handler; `requestMessages()` maps all messages; per-message fresh token carrying `conversation_id` (FE memory only); limits line 93 |
| `app/services/ai/chat/config.rb` | Provider/model caps: `MODEL=gemini-3.5-flash-lite`, `MAX_OUTPUT_TOKENS=2_048`, `TEMPERATURE=0.6`, rate caps 5/min, 50/day |
| `ai_stream/main.go` | `handleStream`: validate → authorize (`Principal{EmployeeID, CompanyID, ConversationID}`, `controlplane.go:28-32`) → Go reports last user question to Rails ingest (async job) → `answerPrompt(ctx, messages, config)` (line 336, no principal today) → stream |
| `ai_stream/selector.go` | **Last 4 messages × 500 chars** (`selectorRecentMessages=4`, `selectorMessageChars=500`, lines 19-20); returns `[]string` ids; strict JSON `{"ids":[...]}`; lookup keys `ids/pages/entries` |
| `ai_stream/prompt.go` | `BuildPrompt`: base docs + selected docs + `noMatchNote` (lines 28-30: deflect to Help Center) when selection empty + `replyRules` |
| `ai_stream/gemini.go` | `geminiBody` (line 171) maps **every** message to user/model contents — stacking already correct, do not touch |
| `ai_stream/docs/chatbot/03-answer-patterns.md` | Always-on patterns; "Keep answers short enough to act on" (line 11); **no explain/confused/follow-up pattern** |
| `app/controllers/test_only/ai_streams_controller.rb` | Test seam (canned SSE); already parses body and reports last user question like Go. Feature spec still submits only one message per scenario |
| `docs/AI_CHAT.md` | Architecture contract (§1.1 trace, §2 contracts, §9.2 selector "last four turns", §10 limits) |

### 3.2 Pain points

1. Turn 2: correct pages selected, concept doc in prompt, yet deflection — no answer pattern covers "explain / I'm confused"; `noMatchNote`/`replyRules` push Help Center.
2. Turn 3: selector window (4×500) drops the original question; last assistant deflection steers selection to `system-help-center`/`system-faq` — cascade.
3. Selector failure (4s timeout/error) silently degrades follow-ups to base-docs deflection.

## 4. Target behavior (acceptance script)

Replay exactly (dev, real key in dev only):

1. "how Permission work? I want to know" → grounded permissions answer (as today).
2. "wait, we have too much context about Permission, Role, Policy and Employee. They confuse me now!" → **simple connected explanation**: employee receives a role → permission switches a policy on for that role → where each is managed. No Help Center deflection.
3. "can you tell me more about it" → **continues roles/permissions topic** with more detail. No "I do not have that information".

Invariants that must NOT regress:

- Genuinely new topic, no matching page → honest "not covered → Help Center" (no-match note still works).
- Explicit support request mid-conversation ("how do I contact support?") → routes to Help Center/FAQ, never carried forward.
- Selector timeout/error → stream still answers from base rules (today's safe fallback).
- Reload → visible thread cleared, new conversation (stateless).

## 5. Data and backend contract

- No DB/schema/route/wire changes. Browser→Go `{messages:[{role,content}]}` unchanged.
- Selector JSON (Go-internal, model-facing) becomes:
  `{"ids":["..."],"follow_up":true}` — `follow_up` optional/absent = false (backward compatible with model habits; existing `ids/pages/entries` alternate keys still accepted).
- Carry-forward store: `map[string][]string` (catalog ids only, never content), mutex-guarded, process lifetime.
- Corpus: edits to ingested `03-answer-patterns.md` → bump `version` 47→48 in `_meta/ingest.yml`, bump that doc's `last_verified`, +1 eval in `_meta/eval-questions.yml` and `expected.evals` 36→37 (checker enforces the count).

## 6. Shared helpers / new modules

| Helper | Responsibility |
|---|---|
| `Selection{IDs []string, FollowUp bool}` (`selector.go`) | Selector return value replacing bare `[]string` |
| `parseSelection(text, catalog)` (`selector.go`, evolves `catalogIDs`) | Extract JSON, validate ids via `catalog.Fetch`, read `follow_up` bool (absent/non-bool ⇒ false) |
| `selectionMemory` (`main.go`) | remember/recall last substantive ids per key |
| `isDeflectionSelection(entries)` (`main.go`) | True iff non-empty and every id ∈ {`system-help-center`, `system-faq`} |
| `hasAssistantTurn(messages)` (`main.go`) | Established-conversation guard |

## 7. Implementation steps

### Step 1 — Selector: full transcript + follow_up flag (tests first)

1. `ai_stream/selector.go`:
   - Delete `selectorRecentMessages`; set `selectorMessageChars = 1000`.
   - `selectorPrompt`: transcript = **all** `selectorConversation(messages)`, each `truncateRunes(content, 1000)`.
   - Add prompt lines (exact substance):
     - `Resolve pronouns such as "it" and "that", and requests like "tell me more about it", against the earliest user question in the conversation, not against the assistant's last message (especially not a deflection to Help Center).`
     - `Route to a Help Center or FAQ page only when the user asks for support or contact help.`
     - `Set "follow_up" to true when the latest user message continues an earlier topic (pronouns, "more", "and how?", short fragments — in any language the user writes) and that topic's pages are the ones needed; set it to false for a new topic and for explicit support/contact/FAQ requests.`
     - Change return instruction to: `Return strict JSON only: {"ids":["..."],"follow_up":true}`
   - `Select` returns `Selection`; failure/no-user ⇒ `Selection{}`. Log line gains `follow_up=%t` (ids + flag only, never content — keep the no-question-text logging rule).
2. Update/add tests in `ai_stream/selector_test.go` (see §8). Existing tests calling `Select` adapt to the new return type.

### Step 2 — Prompt: follow-up continuation in the no-match note

1. `ai_stream/prompt.go` `noMatchNote`: insert the follow-up rule, e.g.:
   `If this is a follow-up to a topic already answered above, continue that explanation simply instead of deflecting. Otherwise, …` (deflection stands for new/uncovered topics).
2. Test in `prompt_test.go`: no-match prompt contains the continuation sentence.

### Step 3 — Explain pattern in the corpus (+ bump)

1. `ai_stream/docs/chatbot/03-answer-patterns.md`: add section **"Explain / I'm confused / tell me more"**:
   - Treat "I'm confused" / "explain the difference" / "tell me more about it" as a request to explain the earlier topic more simply/fully; resolve "it/that/them" against the *user's earlier question*, not the assistant's last message.
   - Fuller structure: (1) define each named thing in one line, (2) show how they connect in order, (3) one concrete example, (4) where each is managed (**Group** → **Item**).
   - Do not send the user to Help Center for an already-covered topic merely because phrasing is conversational; still stay inside the documentation and say so if a connection isn't documented.
   - Include the worked example (keep accurate vs `concepts/access-control.md`): role = named access profile (e.g. Cashier); policy = one capability — action (read/create/update/delete) on one kind of record, sometimes branch-limited; permission = the link switching that policy on for a role; employee receives a role at creation; managed in **Authorization → Roles / Permissions**, chosen in **Organization → Employees**.
2. Bump `last_verified` in that doc to the change date; bump ingest `version` 47→48.
3. Add one eval to `_meta/eval-questions.yml` (single-turn form, checker only counts):
   `explain-confused-access`: question "Permission, Role, Policy and Employee confuse me. Explain the difference simply and how they connect."; expect the role/policy/permission/employee-receives-role sentence; `must_not` includes `http` and the Help Center open-line. Set `expected.evals: 37`.

### Step 4 — Carry-forward in Go (structural only, no text matching)

1. `ai_stream/main.go`:
   - Add `selectionMemory` (§6) + `selections` field on `app`, init in `newApp`.
   - Change `answerPrompt(ctx, messages, config)` → `answerPrompt(ctx, principal Principal, messages, config)`; call site line 305 already has `principal`. Key = `principal.ConversationID`, else `principal.EmployeeID` (staff/legacy tokens have no `conv`).
   - After `selected = ExpandCompanions(Fetch(selection.IDs))`, apply exactly:
     1. `recalled = mem.recall(key)` (snapshot **before** remembering current).
     2. If `selected` non-empty and not deflection-only → `mem.remember(key, ids(selected))`.
     3. If `selection.FollowUp && hasAssistantTurn(messages) && (len(selected)==0 || isDeflectionSelection(selected))` and `recalled` non-empty → entries = `ExpandCompanions(Fetch(recalledIDs ++ nonDeflectionIDs(selected)))`; log `[chatbot] carry-forward ids=...` (ids only). Return entries.
     4. Else return `selected` unchanged.
   - Never remember empty/deflection-only selections; never store content.
2. Unit tests for `isDeflectionSelection`/`hasAssistantTurn` (table tests in `main_test.go`).

### Step 5 — Feature proof (two-message conversation)

1. Read current `spec/features/companies/chats/show_spec.rb` + `TestOnly::AiStreamsController` first (seam already reports last user question via `Ai::Chat::RecordUserMessage`; mirror the existing "records the submitted question" waiting pattern for the async job).
2. Add scenario: submit Q1 → wait for canned streamed answer → submit follow-up → wait → assert **two** `AiChatMessage`s under the **same** `AiChatConversation` (employee/company correct) and second answer rendered. No seam change expected.

### Step 6 — Docs

1. `docs/AI_CHAT.md`: §1.1 Step 5 (full transcript, 1,000 chars, `follow_up`, carry-forward), §9.2 (same + JSON shape), §9.3 (no-match follow-up sentence), §10 (carry-forward = in-process memory, per-instance limit like the stream lock; reload still clears).
2. Run `bin/check_chatbot_docs --strict --verify-index`; if it complains only about `last_verified` date drift in `01-navigation-map.md`, run `bin/build_chatbot_index` in the same change (still one corpus bump).

## 8. Tests (mock-only; paired success+failure per AGENTS)

### Feature specs (primary proof)

- New: two submits → same conversation, both questions recorded, follow-up answer renders.
- Existing scenarios stay green (mount, single stream, capture-failure isolation, rate limit).

### Go tests

- Selector (update `selector_test.go`):
  - full transcript: oldest user message present even with >4 messages; per-message truncation at 1,000 (1100-char message cut, `...` marker);
  - prompt contains earliest-question resolution + support-routing + `follow_up` instructions;
  - parsing: `follow_up:true` ⇒ true; absent ⇒ false; non-bool ⇒ false; malformed JSON ⇒ empty selection, no error propagation.
- Prompt (`prompt_test.go`): no-match prompt contains continuation sentence; with entries selected, no-match note absent (existing behaviour).
- Stream integration (`main_test.go`, pattern: `TestStreamUsesTheCorpusPrompt` with `httptest` fake Gemini/Rails, helpers `geminiTextResponse`, `runtimeRails`, `writeCorpus`/`testCorpusFiles` in `corpus_test.go`):
  - Success: turn 1 selector → `{"ids":["hr-shifts"],"follow_up":false}`; turn 2 (3-message history, stub selector → `{"ids":["system-help-center"],"follow_up":true}`) ⇒ answer prompt contains the HR shifts doc, does **not** contain the help-center body, and captured contents = 3 stacked messages in order. (Add a tiny `system-help-center` page to the test corpus map, mirroring `testPageDoc` front-matter shape; override `config.maxMessages/maxChars` for the multi-turn body.)
  - Failure/paired: turn 2 with `follow_up:false` + help-center ids ⇒ prompt contains the help-center doc (no carry-forward — explicit support/new-topic path intact).
  - Selector HTTP 500 ⇒ stream still 200 from base docs (existing fallback spec covers; keep green).
- Request/model specs: no contract changes — run chats request + `spec/services/ai/chat` as regression only.

## 9. Documentation

- `docs/AI_CHAT.md` — §1.1 Step 5, §9.2, §9.3, §10 as in Step 6.
- Corpus: `03-answer-patterns.md`, `_meta/ingest.yml` (version + expected.evals), `_meta/eval-questions.yml`; regenerate index only if the checker demands it.
- No `docs/MODEL_CALLBACKS.md` (no callbacks), no dictionary/`translate()` (no UI copy), no constants/env changes (`bin/check_env` unaffected).

## 10. Verification (tiered recipe, stop on first failure)

```bash
docker compose build ai-stream   # go vet + go test gate the image build
bin/parallel_rspec spec/features/companies/chats/show_spec.rb
bin/parallel_rspec spec/requests/companies/chats_controller_spec.rb spec/requests/internal/ai spec/services/ai/chat
bin/rubocop
bin/brakeman --no-pager
bin/check_chatbot_docs --strict --verify-index
```

No migrations ⇒ no `bin/parallel_reset` needed. No UI/color/env/time changes ⇒ `bin/check_colors`, `bin/check_time`, `bin/check_env` not triggered (state this in PR).

Manual smoke test (dev stack; real key exists only in dev credentials/ENV — never in tests):

1. `bin/dev` → company → **AI Assistant → Chat**.
2. Replay the 3-message script in §4; expect explanation on turn 2, continuation on turn 3.
3. ai-stream logs: `messages=1/3/5`; turn-3 line shows `follow_up=true` and/or `[chatbot] carry-forward ids=...`; answer does not deflect.
4. Ask "How do I contact support?" → still routes to Help Center.
5. Reload page → thread cleared, next question starts a new conversation (expected stateless behaviour).

## 11. Risks / notes

- `follow_up` flag reliability rests on the same selector model that already resolves pronouns; temperature 0; failure mode = today's behaviour (no carry), never worse than status quo.
- Selector input grows from ≤2,000 to ≤20,000 chars worst-case (session cap); catalog still dominates (~46k). Watch the 4s selector timeout in logs (`elapsed_ms`).
- Carry-forward memory is per Go process — multi-instance deploy would need a shared store (already a documented limit for the stream lock); out of scope.
- If live replay shows the model still deflecting on turn 2 despite the pattern, the next lever is the answer-pattern wording/`00-ai-rules.md`, **not** caps (locked) — iterate there with the eval rubric.

## 12. Out of scope

- Token/message caps; persistent answers or selection storage; embeddings/RAG; model/provider change; UI changes; credit deduction; production wiring of `ai-stream`.

## 13. Definition of done

- [ ] §4 script: turn 2 explains, turn 3 continues (manual live replay evidence) — **pending: user replays the 3 messages in dev** (`bin/dev`, rebuild ai-stream first)
- [x] Selector: full transcript, `follow_up` parsed/logged, no word-list heuristics anywhere in Go
- [x] Carry-forward keyed by conversation, ids-only, RAM-only; deflection-only never remembered
- [x] Feature spec green (10/10); Go tests green via image build; paired failure cases present
- [x] `bin/check_chatbot_docs --strict --verify-index` passes; corpus bumped exactly once (47→48)
- [x] `bin/rubocop` + `bin/brakeman` clean; `docs/AI_CHAT.md` updated; caps/wire contract unchanged
- [x] No real provider key in any test; no new persisted personal data
