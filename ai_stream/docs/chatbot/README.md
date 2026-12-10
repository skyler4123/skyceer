# Skyceer chatbot knowledge base

Maintainer documentation. **Not ingested** — see `_meta/ingest.yml` for what is.

This directory is the only source the Skyceer product chatbot answers from. A wrong
doc is worse than a missing one: it sends a user to a screen that is not there. Every
mechanically checkable lie has a guard in `bin/check_chatbot_docs`.

## What the bot may say

- the real sidebar path: group → item
- the exact label of a control and what it does
- the kind of result: opens a page, opens a dialog, updates in place, posts, downloads, prints
- who can use a screen, in user terms
- an exact error message and what to do about it
- “not available yet”

It never gives a web address. The corpus is sidebar-only by decision: the chat UI
cannot supply a company id, so a URL in an answer cannot be trusted, and internal
addresses are forbidden anyway.

## How Chat uses the corpus

Chat does not upload the corpus to a provider. The Go streamer
(`ai_stream/`) reads the `ingest.yml` allowlist, always includes `00-ai-rules`,
`01-navigation-map`, `02-glossary`, and `03-answer-patterns`, and asks the chat
model to pick up to five page/FAQ/concept/task entries from a generated catalog for
the current conversation (`corpus.go`, `catalog.go`, `selector.go`).
`04-ui-labels.md` is added
for label questions and for questions written in Vietnamese, so screen and button
names use the official translations. The composer is `prompt.go`; the answer path
is in `docs/AI_CHAT.md` §9. Rails never reads the corpus.

Consequences for writers:

- `id`, `title`, `group`, `sidebar_item`, and the first paragraph of “What is this
  page for?” are the routing signals. Keep that paragraph short and specific.
  Concepts and tasks route on their purpose paragraph the same way.
- FAQ `##` headings are routing questions; write them the way users ask.
- A page whose purpose is vague may never be selected. That is a doc bug, not a
  model bug; fix the purpose or the title.
- There is no sync button. A deploy updates the corpus. In development,
  `CHATBOT_RELOAD=true` (the compose default) reloads an edited doc on the next
  message; production loads it once at startup.

## Layout

```text
ai_stream/docs/chatbot/
  00-ai-rules.md            charter: what the bot may and may not do
  01-navigation-map.md      generated: every group and item, plus mobile
  02-glossary.md            product terms
  03-answer-patterns.md     answer shapes for where/what/error/missing
  04-ui-labels.md           generated: English -> Vietnamese label map
  pages/<group>/*.md        one doc per sidebar screen (81)
  pages/operations/*.md     one doc per operation console (5)
  pages/mobile/*.md         one doc per mobile-only screen (6)
  pages/coming-soon/*.md    the two unavailable groups (2)
  concepts/                 cross-cutting ideas (stock, access control, ...)
  tasks/                    step-by-step jobs
  errors/                   error patterns shared across pages
  faq/                      generated: English mirror of the in-app FAQ
  _meta/                    generated and audit data — never ingested
```

The 94 screens are derived, not listed by hand: 81 sidebar items + 5 consoles +
2 coming-soon groups + 6 mobile screens. `_meta/coverage.md` tracks which have docs.

## Page doc contract

Front matter:

```yaml
---
id: authorization-policies
title: Policies
kind: sidebar
group: Authorization
sidebar_item: Policies
mobile: web-only        # web-only | both | mobile-only | none
audience: [employee]    # employee | owner | admin
permissions: owner-only # owner-only | permission-based | not-available
depth: quick            # quick | deep
related: [authorization-roles, concept-access-control]
last_verified: 2026-12-05
---
```

`group` and `sidebar_item` must match `_meta/page-index.yml` exactly. `permissions`
must never ship as `to-verify`; read the policy and state it in user terms.

Ten sections, in order:

1. `## What is this page for?`
2. `## Where do I find it?`
3. `## What do I see?`
4. `## Buttons and destinations`
5. `## Rules and consequences`
6. `## If something goes wrong`
7. `## Why can't I see it?`
8. `## Mobile`
9. `## Related pages`
10. `## Not available yet`

The buttons table uses exactly four columns — `Control | Exact label | What it does |
Destination` — and describes destinations in words, never as addresses.

## Concept and task doc contract

Concepts and tasks are cross-screen knowledge, not screens: they teach the
pattern behind a question the page docs cannot answer alone (for example, how
a specialized kind of record is built from a base record). They have no
sidebar item, no permissions block, and no buttons table.

Front matter:

```yaml
---
id: concept-dynamic-specialization   # concept-<slug> or task-<slug>
title: Specialized kinds of records
kind: concept                        # concept | task
related: [task-create-a-specialized-kind, platform-categories]
last_verified: 2026-12-10
---
```

Rules, enforced by `bin/check_chatbot_docs`:

- The first `##` section is `## What is this concept for?` (concepts) or
  `## What is this task for?` (tasks), and its first paragraph is the
  catalog purpose the selector routes on — keep it short (the loader
  truncates it to 240 runes), general, and specific about when to use it.
  Examples inside are illustrations, never the doc's subject.
- `related` must list at least one existing doc id.
- File counts are pinned in `_meta/ingest.yml` under `expected.concepts`
  and `expected.tasks`, so a dropped doc fails the guard.
- No internal names, raw field keys, or addresses — same forbidden list as
  page docs.

## Commands

```bash
bin/build_chatbot_index            # regenerate the page index, route map, navigation map, coverage
bin/build_chatbot_index --check    # fail when any of them drifted from the code
bin/build_chatbot_labels           # regenerate 04-ui-labels.md from the dictionary
bin/build_chatbot_faq              # regenerate the English FAQ mirror
bin/build_chatbot_faq --self-test
bin/check_chatbot_docs             # the guard
bin/check_chatbot_docs --strict    # warnings fail too
bin/check_chatbot_docs --verify-index
```

`bin/build_chatbot_index` reads the sidebar registry, the operation types, the mobile
routes, `bin/rails routes`, and the FE URL helper map. It fails when the front end and
the server disagree about a route, when a mobile route is undocumented, or when the
expected counts change. That is intentional: a new screen needs a doc, not a guess.

**Trap:** line 78 of the sidebar registry packs three items onto one line, so counting
lines reports 78 items instead of 80. The generator parses entries; keep it that way.

## Writing a page doc

1. Open the real screen and the page's Stimulus controller.
2. Run `bin/extract_chatbot_controls <page-id>` for a draft control inventory.
3. Fill every section from what the screen actually does. No invented controls.
4. Read the policy for `permissions`, in user terms.
5. Add the screen's controller to `_meta/sources.yml`.
6. Run `bin/check_chatbot_docs --strict` and `bin/build_chatbot_index --check`.
7. Only then mark it `depth: quick` (deep guides come after all 94 are covered).

## When a feature changes

A page doc that describes an old screen is a wrong answer, not a missing one.

1. Run `bin/chatbot_docs_for <changed path>...`, or `bin/chatbot_docs_for --changed` to map
   the working tree. It prints the page id and doc file for every screen the files belong
   to, and flags docs that are not part of the change.
2. If a path maps to nothing, add the screen's source to `_meta/sources.yml` in the same
   change.
3. Update the page doc — controls, destinations, rules, permissions, errors, mobile parity —
   and set `last_verified` to the change date.
4. Bump the corpus version: increment `version` by 1 in `_meta/ingest.yml`. One bump per
   change, not per file. The admin AI Providers page shows this version; the prompt is
   composed per request, so the bump records the change rather than invalidating a cache.
5. Regenerate what is derived: `bin/build_chatbot_labels` for labels,
   `bin/build_chatbot_faq` for FAQ copy, `bin/build_chatbot_index` for sidebar, route,
   console, or mobile changes.
6. Run `bin/check_chatbot_docs --strict --verify-index`.

A refactor or an internal rename needs no doc change, but say so rather than skipping
silently.

## Rules

- No dead links. Every relative link must resolve.
- No addresses in ingested docs.
- No source paths, class names, table or field names, ids, tokens, or secrets.
- English only, except the Vietnamese column of `04-ui-labels.md`.
- No promises, dates, or roadmap items.
- Do not edit `_meta/page-index.yml`, `_meta/route-map.yml`, `_meta/coverage.md`, or
  `01-navigation-map.md` by hand — regenerate them.
- `_meta/ingest.yml`'s `version` is the corpus version. Bump it whenever an ingested file
  changes; it is metadata and stays out of the ingested text.
- Do not modify `docs/business_analysis/`; it is the audit record.
