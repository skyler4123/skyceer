# Parallel Test Execution

> **Status**: Active. Tests run **inside Docker only**, via the `test`
> service in `docker-compose.test.yml` (overlay on the dev stack). Three
> wrappers front that service: `bin/parallel_rspec` (default, parallel),
> `bin/rspec` (single-process), and `bin/parallel_reset` (test DB reset).
> `bundle exec rspec ...` remains the spec identity in other docs; this
> doc covers how the agent actually runs specs locally. CI is separate:
> GitHub Actions runs single-process `bundle exec rspec` via
> `docker-compose.rspec-test.yml` (bucketed) — that file is CI-only,
> never used locally.

## 1. Rule

- **ALWAYS run tests with `bin/parallel_rspec`** (see §2). Default is
  `bundle exec parallel_rspec -n 12` in the test container — worker isolation
  (`TEST_ENV_NUMBER`) and retries (§5) only activate under parallel.
  12 workers is the Docker default (not the old host-era 14): the test
  container shares the host with the whole dev stack, and 14 Chromium
  workers inside one container starve and flake.
- **NEVER** run `parallel_rspec` or `rspec` on the host — host Ruby/Rails no
  longer resolves the Docker service names in dev/test credentials.
  (Inside the test container, `bin/rspec` detects the missing docker CLI
  and acts as the plain rspec binstub — the `parallel_tests` gem invokes
  it that way for its workers. Do not "simplify" that fallback away.)
- **NEVER** use `docker-compose.rspec-test.yml` locally — it is the CI file
  (single-process, fresh throwaway services). Local runs use
  `docker-compose.yml` + `docker-compose.test.yml` via the wrappers.
- Single-process `rspec` is used **only** via `bin/rspec` for: debugging
  one spec, and the §7 allowlist.
- **NEVER** re-run parallel setup except for the §3 cases, and **NEVER**
  re-run parallel to "double-check" a §7 allowlist failure.

## 2. Commands

| Scope | Command |
|---|---|
| Full suite (parallel) | `bin/parallel_rspec` |
| Subset / single file (parallel) | `bin/parallel_rspec spec/features/admin spec/features/mobile` |
| Worker-count override | `bin/parallel_rspec -n 4 spec/models/company_spec.rb` |
| Single file, single-process rspec | `bin/rspec spec/models/company_spec.rb` |
| Reset test databases | `bin/parallel_reset` |
| Ad-hoc runner in test container | `docker compose -f docker-compose.yml -f docker-compose.test.yml --profile test run --rm -T test bundle exec rails runner '…'` |

Each wrapper ensures the infra services are up, waits for Postgres
readiness, and propagates exit codes. `bin/parallel_rspec` prepares the
parallel worker databases on first use (§3.1); `bin/rspec` likewise
prepares the unnumbered test databases. `bin/parallel_rspec` prefixes
`-n 12` unless the caller already passed `-n`. `bin/rspec` requires at
least one path (bare `bin/rspec` is a usage error — the full suite is
`bin/parallel_rspec`); `bin/parallel_reset` takes no arguments.

Under the wrappers, the compose invocation is:

```bash
docker compose -f docker-compose.yml -f docker-compose.test.yml \
  --profile test run --rm -T test bundle exec parallel_rspec -n 12 [paths]
```

(`parallel_rspec -n 12` is also that service's default command in
`docker-compose.test.yml`; the wrappers override it per run.)

## 3. Setup & migration recovery

### 3.1 First-time setup (automatic)

`bin/parallel_rspec` probes the dev Postgres for both `skyceer_test2` and
`queue_test2`. If either is missing it runs, once:

```bash
bundle exec rake parallel:create parallel:load_schema
```

`bin/rspec` probes the unnumbered `skyceer_test` and `queue_test` the
same way and runs `bundle exec rails db:prepare` if either is missing.

Setup is deliberately **unbounded**: with no count argument the gem
creates databases up to the machine's processor count (`skyceer_test`,
`skyceer_test2` … + `queue_test*`, per-worker SQLite cable/cache). The
run-time worker count (`-n 12` by default) only needs the first few, so
raising it later needs no re-setup. Note queue test databases
live on the **main** Postgres in Docker (test credentials), unlike the old
host flow where they were on the dedicated queue instance — a host-era
volume may have the primary DBs but not the queue ones, which is why the
probe checks both.

### 3.2 Migration recovery (parallel_rspec fails on migration)

When a run fails with `PendingMigrationError`,
`relation does not exist`, or a schema mismatch right after a new migration,
do a full reset — drop everything, then recreate from the current schema:

```bash
bin/parallel_reset
```

That runs `parallel:drop` (tolerated if the DBs don't exist yet),
`parallel:create`, `parallel:load_schema`, then `parallel:migrate` in
one container invocation. `load_schema` is the fast, deterministic path
(from `db/schema.rb`); the trailing `migrate` is a cheap no-op check
when the schema is current. When verifying the migration itself replays
cleanly from scratch, replace `load_schema` with `migrate` via the raw
compose one-liner in §2 (drop → create → migrate, no schema load).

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

## 4. Workflows

### 4.1 Setup before starting the dev compose (first time)

Full checklist: `docs/ENVIRONMENT.md` §1.3. Short version:

1. Docker + Compose v2 available where you run commands.
2. Local (untracked) keys present: `config/credentials/development.key`,
   `config/credentials/test.key`.
3. `RUSTFS_PUBLIC_ENDPOINT_URL` has no coded default; test
   credentials set it to `http://storage:9000` (dev credentials:
   `http://localhost:9000`) so presigned storage URLs are signed for
   the browser-reachable host; no `/etc/hosts` alias needed (see
   `docs/ENVIRONMENT.md` §1.3).
4. `docker compose build web` (and after every `Gemfile.lock` change;
   code changes themselves are served from the bind mount).

### 4.2 Start the dev compose

```bash
bin/dev                     # foreground: full stack, Ctrl-C stops it
# or detached:
docker compose up -d
curl -s -o /dev/null -w '%{http_code}\n' http://localhost:3000/   # expect 200/302
docker compose logs -f web  # follow app logs
docker compose down         # stop everything
```

`bin/dev` exports the development master key so compose interpolation
cannot pick up a wrong-environment key from `.env`. Ad-hoc dev runner
(needs the stack up): `docker compose exec web bin/rails runner '…'`.
When `web` is stopped/broken, `bin/docker_shell <command…>` runs any
command in an ephemeral dev web container instead (e.g.
`bin/docker_shell bundle exec rails db:create:queue` +
`db:schema:load:queue` to rebuild a fresh queue database from
`db/queue_schema.rb`; one-off code snippets via
`bin/docker_shell bundle exec rails runner 'User.all.count'`).
`bin/docker_console` (no arguments) opens an interactive rails console
in an ephemeral dev web container the same way — it needs a terminal
and works while `web` is stopped/broken.

Rescue flow when `web` will not start (e.g. broken or fresh databases):
`bin/resetdb` (drop + create + migrate — schema only) then `bin/seed`
(demo data only), then start dev again. Both run in ephemeral containers
and do not need the `web` service running.

Note: the dev `web` service has **no CSS watcher** (that lived in the old
host `Procfile.dev`). After editing classes, rebuild styles with
`docker compose exec web bin/rails tailwindcss:build`, or rebuild the
image (`docker compose build web`).

### 4.3 Parallel tests (default)

```bash
bin/parallel_rspec                                            # full suite, 12 workers
bin/parallel_rspec spec/features/companies/chats              # subset
bin/parallel_rspec spec/models/company_spec.rb                # single file, still parallel
```

### 4.4 Single test via rspec (single-process, in Docker)

```bash
bin/rspec spec/models/company_spec.rb
bin/rspec spec/features/companies/company_tickets/websocket_spec.rb   # §7 allowlist
```

Use for one-off debugging (full output, no worker splitting) and §7 files.
It runs against `skyceer_test` (no `TEST_ENV_NUMBER` suffix); `bin/rspec`
prepares `skyceer_test` + `queue_test` automatically on first use (§3.1),
and the `parallel:*` tasks (including `bin/parallel_reset`) also cover
the unnumbered databases.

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
| `database "queue_test" does not exist` | Queue worker DBs not prepared on the main Postgres → `bin/parallel_rspec` auto-prepares when its probe (primary + queue) fails; or run §3.2 reset |
| `relation does not exist` on worker N | Worker DB not migrated → §3.2 reset |
| `PendingMigrationError` / schema mismatch after a new migration | Worker DBs drifted → full reset per §3.2 |
| Migration error mentions `queue/cable/cache_schema.rb` | Expected: owner read-only by design; primary schema already dumped → ignore (§3.3) |
| `PG::ConnectionBad` / `could not translate host name` inside test container | A service-name value is wrong or the infra is down → `docker compose ps`; the wrappers ensure infra on every run. Never fall back to host runs |
| `AEAD authentication tag verification failed` (credentials decrypt) | Wrong-env master key interpolated (e.g. `.env` key in dev `web`) → start dev via `bin/dev` (exports the dev key); test container needs no env key (bind-mounted `test.key`) |
| Flaky feature passes alone, fails in suite | Retries only run under parallel — repro must also use `bin/parallel_rspec <path>` (parallel). Exception: §7 allowlist — repro with `bin/rspec <file>` |
| Stale Meilisearch hits across workers | Index suffix missing → workers must run under parallel (`bin/parallel_rspec`, not single rspec) |
| §7 allowlist file fails under parallel | Known parallel-incompatible — do NOT treat as regression, do NOT re-run parallel. Verify once with `bin/rspec <file>`; if green, move on |

## 7. Known parallel-incompatible specs (allowlist)

These files pass with single-process `rspec` but fail under
`bundle exec parallel_rspec -n 12`. The failure under parallel is expected
and does not block. Do NOT ignore the files — still verify them — but a
parallel-only failure is OK.

| File | Verify with |
|------|-------------|
| `spec/features/companies/company_tickets/websocket_spec.rb` | `bin/rspec spec/features/companies/company_tickets/websocket_spec.rb` |

Rules for allowlist files:

- **ALWAYS** verify with single-process `bin/rspec <file>`.
  If green, treat as pass even when the same file fails under parallel.
- **NEVER** re-run `parallel_rspec` on these files to "double-check" —
  one parallel failure is enough signal; repeated parallel runs waste time
  and stay flaky.
- **NEVER** "fix" these specs to force parallel-green without a proven root
  cause (websocket timing / multi-worker resource contention). Report the
  parallel failure as known, note the single-process pass, and move on.
- When running the full suite with `parallel_rspec`, a failure limited to
  an allowlisted file is OK to set aside after the single-process check passes.

---

*See also: `docs/ENVIRONMENT.md` (credentials/topology + §1.3 setup
checklist), `docs/FLAKY_TESTS.md` (spec identity + flake patterns),
`docs/MEILISEARCH.md` §6 (test indexing), `docs/CACHE.md` (Redis/DB test
isolation).*
