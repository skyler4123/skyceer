# One-off boot tasks: named blocks that run exactly once when an eligible
# process boots — a web (Puma) server or a standalone job (bin/jobs)
# process, per each block's run_on: setting — tracked in the boot_tasks
# ledger so later boots on either fleet skip them. See docs/BOOT_TASKS.md.
#
# The process fleet is detected by BootTask.detected_process_type: console,
# rake, runner, and tests never trigger it. Failures are logged, never
# fatal — the server (or job supervisor) always starts.
#
# NOTE: BootTask is an app constant, so it cannot be referenced while this
# initializer file is still loading (autoload paths are set up afterwards).
# Registry lines therefore live INSIDE the after_initialize block below.
Rails.application.config.after_initialize do
  process_type = BootTask.detected_process_type

  next unless process_type

  # --- One-off boot task registry (normally EMPTY) ---
  # To run a one-off fix/backfill on next deploy, add one dated line here:
  #
  #   BootTask.define("2026-12-19_repair_product_codes", envs: [ :production ]) { ... }
  #
  # `envs:` optionally restricts a block to specific environments
  # (e.g. [:development], [:development, :test, :production], or one symbol);
  # omitting it runs everywhere the boot guard passes.
  #
  # `run_on:` optionally selects the runner fleet: `:web` (default, Puma/web
  # boots only), `:job` (standalone bin/jobs boots only — for work that must
  # not block web boot), or `:any` (first eligible boot of either fleet
  # claims the name). The chosen fleet is stored on the row as runner_type.
  #
  # The block must be idempotent; renaming it is the deliberate re-run path;
  # it must not put personal data into errors or logs. See docs/BOOT_TASKS.md.
  #
  # Demo greeting: repeatable + development-only + any fleet, so it prints
  # on every local web and job boot until this block is removed from the
  # registry. Delete it once you have seen the mechanism work. See
  # docs/BOOT_TASKS.md ("Repeatable blocks").
  BootTask.define("2026-12-19_demo_greeting", envs: [ :development ], run_on: :any, repeat: true) do
    Rails.logger.info("[BootTaskDemo] Hello! #{BootTask.detected_process_type} instance #{Socket.gethostname} (pid #{Process.pid}) started.")
  end

  # Backfill company payment-method appointments for companies created
  # before the External QR catalog row existed (setup is find-or-create,
  # so this only adds the missing rows — External QR starts inactive).
  # Remove this line once the task has completed everywhere.
  BootTask.define("2026-12-22_backfill_external_qr_appointments", run_on: :any) do
    system_company_ids = System.where.not(company_id: nil).pluck(:company_id)
    Company.where.not(id: system_company_ids).find_each do |backfill_company|
      backfill_company.setup_payment_method_appointments
    end
  end

  begin
    BootTask.run_all(runner_type: process_type)
  rescue StandardError => e
    Rails.logger.warn("[BootTask] Boot task check failed: #{e.class}: #{e.message}")
  end
end
