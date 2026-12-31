# Test Priority

> **⚠️ MANDATORY**: Coding agents must follow this priority order when writing and
> verifying test cases. A passing lower-priority spec never excuses a failing
> higher-priority spec.

---

## 1. Priority Order (most → least important)

1. **Feature (system) tests** — `spec/features/**`, `spec/system/**`. These exercise the real end-to-end flow (browser + Rails + DB) the user actually experiences.
2. **Model tests** — `spec/models/**`. These protect invariants, validations, and business logic at the data layer.
3. **Request specs** — `spec/requests/**` (and job/service specs where applicable). These cover controller/service edge cases not reachable from a feature test.

## 2. The Core Rule

**A passing request spec does NOT count as proof of correctness.**

It is nonsense (and not acceptable) for a request spec to pass while the corresponding feature test fails. Feature tests are the source of truth for "does this actually work for the user." If the feature test fails, the work is not done — fix the code (and/or the test, if the test is wrong) until the feature test passes, regardless of how green the request/model specs are.

## 3. What this means when writing tests

- When adding or changing behavior, write or update the **feature test first (or alongside)** the implementation. Model tests come second. Request specs only for edge cases not coverable by a feature test.
- **Never declare a task complete based on request/model specs alone** when a feature test exists or is reasonably expected for that behavior.
- Do not weaken, skip, or delete a feature test to make the suite green. If a feature test is genuinely obsolete, remove it deliberately and note why — but never as a shortcut to green.
- When a request spec and a feature spec disagree about expected behavior, the **feature spec wins**; reconcile the request spec to match, not the other way around.
- Paired success + failure cases (see `AGENTS.md` Testing) apply at every level, but the feature-level pair is the one that must be green to ship.

## 4. Verification order

When running tests to verify work, run in priority order and stop on the first failure:

1. Feature tests for the touched area.
2. Model tests for the touched models.
3. Request/service/job specs for the touched code.

A green lower tier never overrides a red higher tier.

### 4.1 The verification recipe

Run each tier as its own `bin/parallel_rspec` invocation (never host `rspec` — see `docs/PARALLEL_TESTS.md` for runner mechanics), in this order, stopping on the first failure. Separate invocations per tier are what make "stop on first failure" and per-tier evidence real; one mixed mega-command loses both.

```bash
# 0. Only on migration/schema drift — otherwise skip:
bin/parallel_reset
# 1. Feature — stop here on first failure:
bin/parallel_rspec spec/features/<touched-area>
# 2. Model + job + service for touched code:
bin/parallel_rspec spec/models/<...> spec/jobs/<...> spec/services/<...>
# 3. Request specs for touched endpoints:
bin/parallel_rspec spec/requests/<...>
# 4. Always:
bin/rubocop
bin/brakeman
# 5. Conditional gates (only what your change touches):
bin/check_colors --strict   # UI/Tailwind    bin/check_env   # env/credentials
bin/check_time              # time display   bin/check_chatbot_docs --strict --verify-index  # user-visible
```

- **Scope:** touched-area paths normally. Run the bare full suite (`bin/parallel_rspec` with no paths) when shared code changes — models/concerns/helpers/constants/migrations.
- **Evidence:** record the exact commands run and their example counts in the plan/PR. A tier is claimed green only with its output; never declare done on a lower tier while a higher tier is red or unrun.
- **Step 0 is conditional:** `bin/parallel_reset` drops and recreates the test databases; run it only on migration/schema drift (see `docs/PARALLEL_TESTS.md` §3.2), never as a routine first step.

**Worked example** — AI chat standards refactor, 2026-12-31 (step 0 ran because the change included a rename migration; the actual request invocation also included `spec/requests/admin/ai_providers_controller_spec.rb`, `spec/requests/internal/ai/chat_authorizations_controller_spec.rb`, and `spec/services/ai/chat/token_spec.rb`):

```bash
bin/parallel_reset
bin/parallel_rspec spec/features/companies/chats/show_spec.rb spec/features/admin/ai_chat_conversations
bin/parallel_rspec spec/models/ai_chat_conversation_spec.rb spec/models/ai_chat_message_spec.rb spec/jobs/ai_chat_messages/record_job_spec.rb spec/jobs/ai_chat_conversations/prune_empty_job_spec.rb spec/services/admin/dashboard_service_spec.rb spec/services/seed/ai_chat_message_service_spec.rb
bin/parallel_rspec spec/requests/admin/ai_chat_conversations_controller_spec.rb spec/requests/internal/ai/chat_messages_controller_spec.rb spec/requests/companies/chats_controller_spec.rb
bin/rubocop
bin/brakeman
```

Result: feature 19 examples, model/job/service 50, request 71 — all 0 failures; rubocop no offenses; brakeman no warnings.

---

*See also: `docs/PARALLEL_TESTS.md` (how to run), `docs/FLAKY_TESTS.md` (feature-test flake patterns).*
