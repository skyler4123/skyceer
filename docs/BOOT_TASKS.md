# One-Off Boot Tasks

> **Status**: Active contract, adopted 2026-12-19 (plan:
> `docs/superpowers/plans/2026-12-19-boot-tasks.md`).
> **Scope**: named blocks in code that must run **exactly once** across the
> eligible fleet — web (Puma) servers, standalone job (`bin/jobs`)
> processes, or either, per the block's `run_on:` setting — e.g. a data
> fix/backfill that ships with a deploy. Not for anything that must run on
> every boot (use global seeding, `config/initializers/seeding.rb`) and not
> for periodic work (use Solid Queue recurring jobs, `config/recurring.yml`).

## How it works

1. Blocks are registered in code in `config/initializers/boot_tasks.rb`.
   That list is normally **empty** — rarely one block, almost never two.
2. `config/initializers/boot_tasks.rb` also owns the trigger:
   `Rails.application.config.after_initialize`, gated by
   `BootTask.detected_process_type` to web server processes (Puma /
   `bin/rails server` → `:web`) and standalone job processes (`bin/jobs`
   → `:job`). Console, rake, `runner`, and the test environment never
   trigger it. (A Puma-embedded Solid Queue supervisor is part of the web
   process and detects as `:web`, never `:job`.) Registration therefore
   happens on both fleets' boots, whichever comes first.
3. **Registration creates the record.** When a `BootTask.define(...)` line
   runs on an eligible boot, a `boot_tasks` row for that **(name,
   environment) replica** is ensured to exist at `status=pending`, stamped
   with the definition's `runner_type` — in every environment the task's
   `envs:` allows (no row is created outside them). The same name may
   therefore have one row per environment (e.g. development and
   production), claimed independently, even in a shared database
   (unique index on `[name, environment]`). Existing rows are never reset,
   so re-registering a finished name leaves its terminal row untouched.
   The one exception: a row still `pending` follows a changed `run_on:`
   (its `runner_type` is updated), since the task has not run anywhere yet.
   A registration write that cannot persist (e.g. DB down) is logged and
   ignored; the in-memory definition still registers.
4. On boot, `BootTask.run_all(runner_type:)` processes definitions in
   registration order:
   - **Environment filter.** A definition registered with `envs:` is skipped
     unless the current `Rails.env` is listed.
   - **Runner filter.** A definition whose `run_on:` names a different
     fleet than this process is skipped untouched (its row stays
     `pending`): `:web` definitions never run on a job boot, `:job`
     definitions never run on a web boot, and `:any` definitions run on
     either — whichever eligible fleet boots first claims the name.
   - **Claim first.** The winner atomically moves the pending row to
     `running`, stamping the claiming instance's `instance_id`
     (`hostname-pid-uuid`), `attempts=1`, and `started_at`. The update
     commits immediately; a unique index on `name` plus the status
     condition make exactly one eligible instance the winner when several
     boot at the same time.
   - **Losers skip.** Any instance that finds the row no longer `pending`
     — `running`, `completed`, or `failed` — skips the block and boots
     normally.
   - **Winner runs inline**, so its own boot waits for the block; other
     instances serve traffic meanwhile. Success marks the row
     `completed`; an exception marks it `failed` with `last_error`, logs a
     warning, and later blocks still run. Boot is never blocked by a
     failure (an unreachable/unmigrated DB is logged and ignored, like
     seeding).

Statuses are terminal per name: `running`, `completed`, and `failed`
rows never re-run under the same name. There is no automatic retry and
no stale-claim reclaim.

### Repeatable blocks (`repeat: true`)

A definition registered with `repeat: true` is the deliberate exception:
it skips the once-only claim and runs on **every** boot of **every**
instance in its runner fleet (`repeat: true, run_on: :job` runs on every
job boot only; `run_on: :any` runs on every web *and* job boot), for as
long as it stays in the registry — but its record still
exists (created at registration, see above) and is updated in place on
each run: `attempts` increments, `instance_id` and timestamps refresh to
the latest boot, and the status reflects that run's outcome (`completed`,
or `failed` with `last_error`). Removing the block from code stops it
immediately; its row remains as history. A raising repeatable block is
logged and skipped that boot; the next boot runs it again.

Use `repeat: true` only for pure side effects that must happen per boot —
never for data changes (those need the once-only claim). The shipped
example is the demo greeting in `config/initializers/boot_tasks.rb`
(development-only, `run_on: :any`): it logs a hello line on each local
boot of either fleet until you delete its block.

## Adding a block

Add one dated line to the registry inside the `after_initialize` block in
`config/initializers/boot_tasks.rb` (above `BootTask.run_all`; app constants
are not available while the initializer file itself is loading):

```ruby
BootTask.define("2026-12-19_repair_product_codes") do
  Product.where(code: nil).find_each do |product|
    product.update_columns(code: "LEGACY-#{product.id}")
  end
end
```

Rules:

- **Optional `envs:` filter.** `envs: [:development]`,
  `envs: [:development, :test, :production]`, or a single
  `envs: :production` restrict the block to those Rails environments.
  Omitting `envs:` runs in every environment (subject to the boot
  guard above). An explicitly empty list is rejected at definition time.
- **Optional `run_on:` fleet.** `run_on: :web` (the default) runs on web
  (Puma) boots only; `run_on: :job` runs on standalone `bin/jobs` boots
  only — use it for work that must not block web boot; `run_on: :any`
  lets whichever eligible fleet boots first claim the name. The value is
  stored on the row as `runner_type`
  (`BOOT_TASK_RUNNERS = { web: 0, job: 1, any: 2 }`). Unknown, `nil`, or
  array values are rejected at definition time. Note: a `:job` task can
  never run where no standalone job process boots — production currently
  runs Solid Queue inside Puma (the `SOLID_QUEUE_IN_PUMA` constant in
  `config/initializers/constants.rb` is `true` and no standalone job
  service runs), so enable a job role before relying on `:job` there;
  until then the row simply stays `pending`.
  Editing `run_on:` for an existing name updates the row only while it is
  still `pending`.
- **Name = identity.** Use a dated slug (`YYYY-MM-DD_short_description`).
  The name is never edited in place — see re-running below.
- **The block must be idempotent.** If the winning instance is killed
  mid-block, the row stays `running` forever and recovery re-runs the
  whole block under a new name; anything it already applied must be safe
  to apply again.
- **Keep it bounded.** The winner's boot waits for the block — a web boot
  or a job supervisor start. `run_on: :job` keeps the wait off web boot,
  but very long work still belongs in a Solid Queue job performed by the
  block itself, not inline here.
- **No personal data in the block's errors or logs.**
  `last_error` stores `"ErrorClass: message"` (truncated to 2000 chars).
  If the block itself touches personal data (classification, hard-delete
  paths, retention), follow `docs/PERSONAL_DATA_PROTECTION.md` at the
  block's call site — `boot_tasks` itself stores no personal data;
  `instance_id` is a machine identifier.
- The registry is read once at boot. In development, restart the server
  after changing definitions.

## Re-running a block (rename to re-run)

Recovery and deliberate re-runs use the same path: fix the code, **rename**
the block, deploy. The new name claims a fresh row and runs once on the
first eligible booted instance. The old row remains as history (`failed` with its
`last_error`, or stuck `running` if its instance died) and is ignored by
every boot. Accept the consequence: re-triggering always needs a code
change + deploy, even for a transient failure.

Once a task has completed everywhere and the deploy has settled, delete
its `define` line from the registry. Orphaned rows are harmless history.

## Inspecting state

```bash
docker compose exec web bin/rails runner \
  "BootTask.order(:name, :environment).pluck(:name, :environment, :runner_type, :status, :attempts, :instance_id, :started_at, :finished_at, :last_error).each { |row| p row }"
```

`status` values come from `BOOT_TASK_STATUSES` in
`config/initializers/constants.rb`
(`running: 0, completed: 1, failed: 2, pending: 3`), and `runner_type`
values from `BOOT_TASK_RUNNERS` (`web: 0, job: 1, any: 2`). A `pending`
row is a registered name that no eligible instance has claimed yet (for a
`:job` task in an environment with no standalone job process, that means
it stays pending until one boots) — or, outside its `envs:`, one that is
never written at all.
