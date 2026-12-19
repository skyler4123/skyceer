# One-off boot tasks: named blocks that run exactly once when a web (Puma)
# server boots, tracked in the boot_tasks ledger so later boots — on this or
# any other web instance — skip them. See docs/BOOT_TASKS.md.
#
# Runs only on web server boot (same guard as seeding.rb): console, rake,
# the job process, and tests never trigger it. Failures are logged, never
# fatal — the server always starts.
#
# NOTE: BootTask is an app constant, so it cannot be referenced while this
# initializer file is still loading (autoload paths are set up afterwards).
# Registry lines therefore live INSIDE the after_initialize block below.
Rails.application.config.after_initialize do
  is_server = defined?(Rails::Server) ||
              $PROGRAM_NAME.include?("puma") ||
              $PROGRAM_NAME.include?("bin/rails server")

  is_cli_or_test = Rails.env.test? ||
                   defined?(Rails::Console) ||
                   File.basename($PROGRAM_NAME) == "rake"

  next unless is_server && !is_cli_or_test

  # --- One-off boot task registry (normally EMPTY) ---
  # To run a one-off fix/backfill on next deploy, add one dated line here:
  #
  #   BootTask.define("2026-12-19_repair_product_codes", envs: [ :production ]) { ... }
  #
  # `envs:` optionally restricts a block to specific environments
  # (e.g. [:development], [:development, :test, :production], or one symbol);
  # omitting it runs everywhere the web-boot guard passes.
  #
  # The block must be idempotent; renaming it is the deliberate re-run path;
  # it must not put personal data into errors or logs. See docs/BOOT_TASKS.md.
  #
  # Demo greeting: repeatable + development-only, so it prints on every local
  # server boot until this block is removed from the registry. Delete it once
  # you have seen the mechanism work. See docs/BOOT_TASKS.md ("Repeatable
  # blocks").
  BootTask.define("2026-12-19_demo_greeting", envs: [ :development ], repeat: true) do
    Rails.logger.info("[BootTaskDemo] Hello! Web instance #{Socket.gethostname} (pid #{Process.pid}) started.")
  end

  begin
    BootTask.run_all
  rescue StandardError => e
    Rails.logger.warn("[BootTask] Boot task check failed: #{e.class}: #{e.message}")
  end
end
