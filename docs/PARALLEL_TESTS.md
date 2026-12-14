# Skyceer Parallel Test Execution

> **Status**: Active. `parallel_tests` is the runner used inside the dev `web` container.
> `bundle exec rspec ...` remains the source of truth for spec identity — all other docs
> keep `rspec` examples. This doc covers only how the AI agent runs tests faster. It is
> runner-swappable; a future tool replaces this doc, not the `rspec` examples elsewhere.

## 1. Rule

- **ALWAYS** run tests inside the container:
  `docker compose exec web bundle exec parallel_rspec -n 12 [paths]`.
  The container resolves `postgres`, `redis`, and `meilisearch` from the test credentials;
  a host process has no route to them. Full suite ~5m vs ~20m single-process. `-n 12` is
  the default — the dev machine handles 12 workers.
- **NEVER** bare `parallel_rspec` without `bundle exec` — it can raise errors.
- **NEVER** `bundle exec rspec` for verification (suites, subsets, single files)
  — single process is too slow. `rspec` appears in docs only as spec identity,
  except for the §7 allowlist (known parallel-incompatible specs).
- **NEVER** run the suite on the host (`bundle exec parallel_rspec …` outside the
  container): `PG::ConnectionBad` / `could not translate host name "postgres"` is the
  expected outcome, and nothing in the repo supports it.
- **NEVER** `docker compose run` a separate container for tests — `exec web` reuses the
  running one, which already carries `TEST_RUN_INSIDE_DOCKER=1`, Chromium, and the
  `sqlite_storage` volume.
- **NEVER** re-run parallel DB setup except for the §3 cases — missing worker DBs (§3.1)
  or migration failure (§3.2).
- **NEVER** re-run parallel to "double-check" a §7 allowlist failure — verify once with
  single-process `rspec`, then move on.

## 2. Commands

| Scope | Command |
|-------|---------|
| Full suite | `docker compose exec web bundle exec parallel_rspec -n 12` |
| Subset | `docker compose exec web bundle exec parallel_rspec -n 12 spec/features/admin spec/features/mobile` |
| Single file / line | `docker compose exec web bundle exec parallel_rspec -n 12 spec/models/company_spec.rb` |

Always keep `-n 12` and the `bundle exec` prefix. Single files also go through parallel —
worker isolation (`TEST_ENV_NUMBER`) and retries (§5) only activate under parallel.
Exception: §7 allowlist files verify with single-process
`docker compose exec web bundle exec rspec <file>` instead.

`TEST_ENV_NUMBER` is set per worker by `parallel_tests`, so each worker keeps its own
Postgres DB, Redis DB, Meilisearch index, and retry state. CI is out of scope: it stays
single-process (`bundle exec rspec` in `docker-compose.rspec-test.yml`) because GitHub
buckets parallelize there.

## 3. Setup & migration recovery

### 3.1 First-time setup (once — already done, do not repeat)

The worker DBs already exist in the compose Postgres (`skyceer_test2..12`,
`queue_test2..12`, per-worker SQLite cable/cache files). Only when they are missing:

```bash
docker compose exec -e RAILS_ENV=test web bundle exec rake "parallel:drop[12]"
docker compose exec -e RAILS_ENV=test web bundle exec rake "parallel:create[12]"
docker compose exec -e RAILS_ENV=test web bundle exec rake "parallel:load_schema[12]"
docker compose exec -e RAILS_ENV=test web bundle exec rake "parallel:migrate[12]"
```

If the DBs already exist, skip these lines.

### 3.2 Migration recovery (parallel_rspec fails on migration)

When `parallel_rspec -n 12` fails with `PendingMigrationError`, `relation does not exist`,
or a schema mismatch right after a new migration, do a full reset — drop everything, then
recreate from the current schema:

```bash
docker compose exec -e RAILS_ENV=test web bundle exec rake "parallel:drop[12]"
docker compose exec -e RAILS_ENV=test web bundle exec rake "parallel:create[12]"
docker compose exec -e RAILS_ENV=test web bundle exec rake "parallel:load_schema[12]"
```

`load_schema` is the default (fast, deterministic from `db/schema.rb`). When verifying the
migration itself replays cleanly, use `migrate` instead of the last line:

```bash
docker compose exec -e RAILS_ENV=test web bundle exec rake "parallel:migrate[12]"
```

Always keep `-e RAILS_ENV=test` and `[12]` (12 workers, matches `-n 12`). All four commands
fan out to `skyceer_test*` + `queue_test*` plus the per-worker SQLite cable/cache files.

### 3.3 Secondary schemas are off-limits

AI is blocked from editing `db/queue_schema.rb`, `db/cable_schema.rb`,
and `db/cache_schema.rb` — they are gem-owned
(Solid Queue / Cable / Cache). If a migration run reports an
error relating to those files, it is OK to ignore: only `db/schema.rb` +
`db/migrate/*` matter for the recovery in §3.2. Never hand-edit a secondary
schema to "fix" a parallel failure.

The three files are **owner read-only by design** — a guard so coding
agents cannot edit them. Any `EACCES`/permission error naming them during
a migration or schema task is expected: `db/schema.rb` is dumped first,
so the message means the primary schema is already done — good news,
ignore it. Never chmod/chown them. Per-command semantics:
`docs/MERGE_MIGRATIONS.md` §5.

## 4. Prerequisites

```bash
bin/dev    # host: docker compose up -d, then follows the web log
```

`bin/dev` starts every service (postgres, redis, meilisearch, websocket, storage, mock-api,
ai-stream) plus the `web` container. Tests then run inside `web`, which decrypts with the
bind-mounted `config/credentials/test.key` — never put `RAILS_MASTER_KEY` in its environment
(ENV wins over the key file; see `docs/IMMUTABLE_OS_SETUP.md` §3.5).

`TEST_RUN_INSIDE_DOCKER=1` is set on that service, so `js: true` specs use the container's
Chromium instead of a host browser.

## 5. Isolation mechanics (why `-n 12` is safe)

| Layer | Mechanism | File |
|-------|-----------|------|
| Postgres | DB name suffixed with `TEST_ENV_NUMBER` (`skyceer_test`, `skyceer_test2`…) | `config/database.yml` |
| SQLite cable/cache | Per-worker file (`test_cable2.sqlite3`, `test_cache2.sqlite3`…) | `config/database.yml` |
| Redis | Per-worker DB number from `TEST_ENV_NUMBER` (`/0`, `/2`…) | `config/redis/shared.yml` |
| Meilisearch | Per-worker index suffix (`Product_test`, `Product_test2`…) | `config/initializers/meilisearch.rb` |
| Runtime balancing | `RuntimeLogger` writes `tmp/parallel_runtime_rspec.log` (gitignored via `/tmp/*`) | `.rspec_parallel` |
| Retries | Enabled only when `TEST_ENV_NUMBER` is present, count 5 | `spec/retry_helper.rb` |

## 6. Troubleshooting

| Symptom | Cause / Fix |
|---------|-------------|
| `relation does not exist` on worker N | Worker DB not migrated → run the setup lines in §3 |
| `PendingMigrationError` / schema mismatch after a new migration | Worker DBs drifted → full reset per §3.2 (`drop[12]` → `create[12]` → `load_schema[12]`, or `migrate[12]` to verify the migration replays) |
| Migration error mentions `queue/cable/cache_schema.rb` | Expected: those files are owner read-only by design (agent guard) and `db/schema.rb` is dumped before them → the error means the primary schema is done; OK to ignore (§3.3, `MERGE_MIGRATIONS.md` §5) |
| Bare `parallel_rspec` raises load error | Missing `bundle exec` prefix → always `bundle exec parallel_rspec` |
| `could not translate host name "postgres"` / `PG::ConnectionBad` | The command ran on the host instead of the container → prefix it with `docker compose exec web` |
| Flaky feature passes alone, fails in suite | Retries only run under parallel — repro must also use `docker compose exec web bundle exec parallel_rspec -n 12`, never bare `rspec` (see `docs/FLAKY_TESTS.md`). Exception: §7 allowlist — repro with `docker compose exec web bundle exec rspec <file>` instead |
| Stale Meilisearch hits across workers | Index suffix missing → check `TEST_ENV_NUMBER` is passed through (see `config/initializers/meilisearch.rb`) |
| §7 allowlist file fails under parallel | Known parallel-incompatible — do NOT treat as regression, do NOT re-run parallel. Verify once with `docker compose exec web bundle exec rspec <file>`; if green, move on |

## 7. Known parallel-incompatible specs (allowlist)

These files pass with single-process `rspec` but fail under
`parallel_rspec -n 12`. The failure under parallel is expected
and does not block. Do NOT ignore the files — still verify them — but a
parallel-only failure is OK.

| File | Verify with |
|------|-------------|
| `spec/features/companies/company_tickets/websocket_spec.rb` | `docker compose exec web bundle exec rspec spec/features/companies/company_tickets/websocket_spec.rb` |

Rules for allowlist files:

- **ALWAYS** verify with single-process `bundle exec rspec <file>` inside the container. If
  green, treat as pass even when the same file fails under parallel.
- **NEVER** re-run `parallel_rspec` on these files to "double-check" —
  one parallel failure is enough signal; repeated parallel runs waste time
  and stay flaky.
- **NEVER** "fix" these specs to force parallel-green without a proven root
  cause (websocket timing / multi-worker resource contention). Report the
  parallel failure as known, note the single-process pass, and move on.
- When running the full suite with `parallel_rspec`, a failure limited to
  an allowlisted file is OK to set aside after the single-process check passes.

---

*See also: `docs/FLAKY_TESTS.md` (spec identity + flake patterns, `rspec` examples stay as-is),
`docs/MEILISEARCH.md` §6 (test indexing), `docs/CACHE.md` (Redis/DB test isolation).*
