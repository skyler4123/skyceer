# FAQ mirror notes

Meta only: never ingested.

## Source

The in-app FAQ page is 20 data modules under
`app/javascript/controllers/companies/faqs/content/`. Each module is an object with
a `key`, a bilingual `title`, and `questions`. Every question has a bilingual
`question` and an `answer` array of blocks: `p`, `note`, `steps`, and `links`.

Current totals: 20 modules, 167 questions.

## Generation

`bin/build_chatbot_faq` walks the modules in filename order and writes
`docs/chatbot/faq/NN_<key>.md`.

What the mirror keeps and drops:

| Source | Mirror |
|---|---|
| `en` strings | kept verbatim, unless a sanitize rule applies |
| `vi` strings | dropped — the corpus is English; the model translates at answer time |
| `p` block | paragraph |
| `note` block | blockquote prefixed **Note:** |
| `steps` block | numbered list |
| `links` block | resolved to sidebar paths; the internal `path` helper never appears |
| front matter | `id`, `title`, `kind: faq`, `source`, `questions`, `last_verified` |

## Link resolution

Each link carries an internal route helper name. The builder looks it up in
`_meta/route-map.yml`, takes the page id, and reads `_meta/page-index.yml` to render
a real destination:

- sidebar screen → `Open **Group** → **Item**.`
- console → `Open **Operations** and start **Console**.`
- mobile screen → `On mobile, open **Screen**.`
- coming-soon group → the link is dropped

When a helper resolves to no documented page, the link is dropped and the helper
name is printed in the build output. It is never guessed. Current build drops
`company_kpi_configs_path` (Performance has no dedicated screen doc yet).

## Sanitize rules

Internal phrasings in the in-app copy are rewritten, not dropped:

| Found | Replaced with |
|---|---|
| `id, company_id, metadata, and timestamps` | `system-managed columns` |
| `price_cents` | `the price field` |

Add a rule only when the build or `bin/check_chatbot_docs` reports the term. A term
that trips the checker without a rule is a real leak and must not be waved through.

## Rebuilding

```bash
bin/build_chatbot_faq            # rewrite the mirror
bin/build_chatbot_faq --self-test
bin/check_chatbot_docs --strict
```

`questions:` in each file and the `faq_files` count in `_meta/ingest.yml` are
verified by the checker, so a dropped module cannot pass silently.
