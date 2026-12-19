# frozen_string_literal: true

# BootTask — Atomic purpose: ledger of one-off blocks that must run exactly
# once across the web and job fleets, on process boot.
#
# Why it exists: global seeding (Seed::Global::Seeder) is idempotent and runs
# on every boot; one-off fixes/backfills need the opposite contract — run once
# on the first eligible instance that boots with the new code, never again, and
# never twice when several instances boot at the same time.
# How it works: blocks are registered in code in
# config/initializers/boot_tasks.rb (usually an empty list). Registering a
# name ensures its ledger row exists (status pending, env-gated; existing
# rows are never reset) — one replica per (name, environment), so the same
# name can exist for development and production side by side. Each block also
# declares its runner fleet (run_on: :web by default, or :job for standalone
# bin/jobs boots, or :any for whichever eligible fleet boots first); the
# chosen fleet is stored on the row as runner_type. On boot, .run_all
# atomically claims each pending
# name (pending -> running, stamped with the claiming instance's instance_id);
# instances that lose the claim skip. The winner runs the block inline, then
# marks the row completed — or failed with last_error on exception. A
# terminal row (completed/failed/stuck-running) never re-runs: fixing the
# code and renaming the block is the deliberate re-run path. Repeatable
# blocks (repeat: true) instead run every eligible boot and update their row in place.
# See docs/BOOT_TASKS.md.
# Main associations: none (infra ledger; no company/user FK, no personal data).
class BootTask < ApplicationRecord
  # --- Constants ---
  class_attribute :definitions, default: []

  # --- Attributes ---
  attribute :permission_resource_name, :string, default: "BootTask"
  attribute :environment, :string, default: -> { Rails.env.to_s }

  # --- Enums ---
  enum :lifecycle_status, LIFECYCLE_STATUS, prefix: true
  enum :status, BOOT_TASK_STATUSES, prefix: true, default: :pending
  enum :runner_type, BOOT_TASK_RUNNERS, prefix: true, default: :web

  # --- Validations ---
  validates :name, presence: true, uniqueness: { scope: :environment }
  validates :environment, presence: true
  validates :runner_type, presence: true
  # A pending (registered, not yet claimed) row legitimately has no instance
  # yet; every claimed/running/repeat-run row must carry one.
  validates :instance_id, presence: true, unless: -> { status_pending? }
  validates :status, presence: true

  # --- Public methods (class) ---
  class << self
    # Register a one-off block under a stable name. The registry is read once
    # at boot (config/initializers/boot_tasks.rb), so changing definitions in
    # development requires a server restart to take effect.
    #
    # `envs:` optionally restricts the block to specific Rails environments,
    # e.g. `envs: [:development]` or `envs: [:development, :test, :production]`
    # (a single environment may be given as one symbol). Omitting it runs in
    # every environment.
    #
    # `repeat: true` makes the block run on every eligible boot of every
    # instance until it is removed from the registry; its row is updated in
    # place on each run instead of being claimed once. Use it only for pure
    # side effects such as the demo greeting in config/initializers/boot_tasks.rb.
    #
    # `run_on:` selects the runner fleet: `:web` (default, Puma/web boots
    # only), `:job` (standalone bin/jobs boots only — for work that must not
    # block web boot), or `:any` (the first eligible boot of either fleet
    # claims the name). A string value is accepted; anything else raises.
    #
    # Registering also ensures the name's ledger row exists (status pending)
    # in the current environment. Existing rows are never reset — except
    # that a still-pending row follows a changed `run_on:` (see
    # ensure_registered).
    def define(name, envs: nil, repeat: false, run_on: :web, &block)
      raise ArgumentError, "boot task name is required" if name.blank?
      raise ArgumentError, "boot task #{name} requires a block" unless block

      normalized_envs = envs.nil? ? nil : Array(envs).map(&:to_sym)
      if normalized_envs&.empty?
        raise ArgumentError, "boot task #{name} envs must not be empty (omit envs to run everywhere)"
      end

      normalized_runner = normalize_runner!(name, run_on)

      self.definitions = definitions + [ [ name.to_s, block, normalized_envs, repeat ? true : false, normalized_runner ] ]
      ensure_registered(name.to_s, envs: normalized_envs, runner_type: normalized_runner)
    end

    # Ensure the (name, environment) replica row exists, creating it at
    # pending when missing. Returns the row, or nil when the target
    # environment is not in `envs` or registration could not be persisted
    # (logged, never raised — registration must not block boot or in-memory
    # definition).
    #
    # A new row is stamped with the definition's runner_type. An existing
    # still-pending row follows a changed runner_type (the task has not run
    # anywhere yet, so nothing is lost); running/terminal rows are never
    # touched — their runner_type is history.
    def ensure_registered(name, envs: nil, environment: nil, runner_type: :web)
      environment ||= Rails.env.to_s
      return nil unless env_applies?(envs, environment)

      record = find_or_create_by!(name: name, environment: environment) do |created|
        created.status = :pending
        created.runner_type = runner_type
      end
      if record.status_pending? && record.runner_type.to_s != runner_type.to_s
        record.update!(runner_type: runner_type)
      end
      record
    rescue ActiveRecord::RecordNotUnique, ActiveRecord::RecordInvalid
      find_by(name: name, environment: environment)
    rescue StandardError => e
      Rails.logger.warn("[BootTask] Could not register #{name}: #{e.class}: #{e.message}")
      nil
    end

    # Claim a name for this instance by atomically moving its pending row to
    # running (registering the name first when missing). Returns the record
    # when this instance won the claim, nil when the name was already
    # claimed or reached a terminal state. The transition commits
    # immediately — callers must NOT wrap the block that follows in a
    # transaction spanning the claim.
    def claim(name:, instance_id:, environment: nil, runner_type: :web)
      environment ||= Rails.env.to_s
      record = ensure_registered(name.to_s, environment: environment, runner_type: runner_type)
      if record.nil?
        # Registration failed for a validation reason (e.g. blank name):
        # surface it loudly instead of silently skipping the task.
        new(name: name.to_s, environment: environment, instance_id: instance_id, status: :pending, runner_type: runner_type).validate!
        return nil
      end

      claimed = where(id: record.id, status: BOOT_TASK_STATUSES[:pending]).update_all(
        status: BOOT_TASK_STATUSES[:running], instance_id: instance_id, attempts: 1,
        started_at: Time.current, finished_at: nil, last_error: nil, updated_at: Time.current
      )
      return nil if claimed.zero?

      record.reload
    end

    # Run every registered definition this instance wins the claim for, in
    # registration order. A raising block is marked failed and logged; later
    # definitions still run. Never raises for block failures (the caller
    # rescues infrastructure failures such as an unreachable database).
    #
    # `runner_type:` is this process's fleet (:web by default, :job for a
    # standalone bin/jobs process — see .detected_process_type). Definitions
    # whose run_on names a different fleet are skipped untouched, exactly
    # like the environment filter; `:any` definitions run on either.
    def run_all(definitions: nil, instance_id: nil, logger: Rails.logger, environment: nil, runner_type: :web)
      definitions ||= self.definitions
      instance_id ||= default_instance_id
      environment ||= Rails.env.to_s
      return true if definitions.empty?

      definitions.each do |name, block, envs, repeat, run_on|
        next unless env_applies?(envs, environment)

        # Legacy tuples (written before run_on existed) have no 5th element;
        # they were web-only tasks, so they keep running as :web.
        run_on = (run_on || :web).to_sym
        next unless runner_applies?(run_on, runner_type)

        if repeat
          run_repeated(name, block, instance_id: instance_id, logger: logger, environment: environment, runner_type: run_on)
          next
        end

        record = claim(name: name, instance_id: instance_id, environment: environment, runner_type: run_on)
        next unless record

        begin
          block.call
          record.mark_completed!
          logger.info("[BootTask] #{name} completed (instance_id=#{instance_id})")
        rescue StandardError => e
          record.mark_failed!(e)
          logger.warn("[BootTask] #{name} failed (instance_id=#{instance_id}): #{e.class}: #{e.message}")
        end
      end
      true
    end

    # Which runner fleet this process belongs to, from its program name:
    # :job for the standalone bin/jobs (Solid Queue) process, :web for a
    # Puma / `bin/rails server` process, and nil for everything that must
    # never trigger boot tasks (test environment, console, rake, runner).
    # The initializer passes no arguments; specs inject program_name and
    # environment. Note a Puma-embedded Solid Queue supervisor is part of
    # the web process and therefore detects as :web, never :job.
    def detected_process_type(program_name: $PROGRAM_NAME, environment: Rails.env.to_s)
      return nil if environment.to_s == "test" || defined?(Rails::Console)

      program_name = program_name.to_s
      basename = File.basename(program_name)
      return nil if basename == "rake"
      return :job if basename == "jobs"
      return :web if defined?(Rails::Server) || program_name.include?("puma") || program_name.include?("bin/rails server")

      nil
    end

    # Unique per claiming process: host + pid + random UUID. Stored on the
    # row at claim time so ops can tell which instance ran a task.
    def default_instance_id
      "#{Socket.gethostname}-#{Process.pid}-#{SecureRandom.uuid}"
    end

    private

    # Repeatable blocks own their output (e.g. the demo greeting logs itself);
    # the runner records the outcome on the name's row and reports failures.
    def run_repeated(name, block, instance_id:, logger:, environment:, runner_type: :web)
      block.call
      record_repeat_outcome(name, instance_id: instance_id, environment: environment, runner_type: runner_type)
    rescue StandardError => e
      logger.warn("[BootTask] #{name} failed (instance_id=#{instance_id}): #{e.class}: #{e.message}")
      record_repeat_outcome(name, instance_id: instance_id, environment: environment, runner_type: runner_type, error: e)
    end

    # Update the repeatable row in place: attempts increments every boot and
    # instance/timestamps/outcome always reflect the latest run. Best-effort:
    # a persistence failure is logged, never raised into boot.
    def record_repeat_outcome(name, instance_id:, environment:, runner_type: :web, error: nil)
      record = ensure_registered(name, environment: environment, runner_type: runner_type)
      return unless record

      now = Time.current
      record.update!(
        status: error ? :failed : :completed,
        attempts: record.attempts.to_i + 1,
        instance_id: instance_id,
        started_at: now, finished_at: now,
        last_error: error ? "#{error.class}: #{error.message}".truncate(2000) : nil
      )
    rescue StandardError => e
      Rails.logger.warn("[BootTask] Could not record outcome for #{name}: #{e.class}: #{e.message}")
      nil
    end

    def env_applies?(envs, environment)
      return true if envs.nil?

      Array(envs).map(&:to_sym).include?(environment.to_sym)
    end

    # A definition applies to this process when its run_on names this fleet,
    # or when it accepts either fleet (:any — first eligible boot claims it).
    def runner_applies?(run_on, runner_type)
      run_on = (run_on || :web).to_sym
      run_on == :any || run_on == (runner_type || :web).to_sym
    end

    # Normalize a run_on: value to one BOOT_TASK_RUNNERS key. Strings are
    # accepted; arrays (use :any instead), nil, blank, and unknown values
    # raise at definition time, before anything is registered or persisted.
    def normalize_runner!(name, run_on)
      normalized = nil
      normalized = run_on.to_sym if run_on.is_a?(Symbol) || (run_on.is_a?(String) && run_on.present?)
      unless normalized && BOOT_TASK_RUNNERS.key?(normalized)
        allowed = BOOT_TASK_RUNNERS.keys.map { |key| ":#{key}" }.join(", ")
        raise ArgumentError, "boot task #{name} run_on must be one of #{allowed} (got #{run_on.inspect})"
      end

      normalized
    end
  end

  def mark_completed!
    update!(status: :completed, finished_at: Time.current, last_error: nil)
  end

  def mark_failed!(error)
    update!(
      status: :failed, finished_at: Time.current,
      last_error: "#{error.class}: #{error.message}".truncate(2000)
    )
  end
end
