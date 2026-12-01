# Ensures the records every environment needs (platform Systems + system
# companies, payment-method catalogs) on server boot.
#
# Global seeding is idempotent and non-destructive, so it runs on every boot.
# Failures are logged, never fatal: an unmigrated or unreachable database must
# not stop the server from starting. CLI tasks, the console, and the test
# environment are skipped; run Seed::Global::Seeder.ensure_all! manually there.
Rails.application.config.after_initialize do
  is_server = defined?(Rails::Server) ||
              $PROGRAM_NAME.include?("puma") ||
              $PROGRAM_NAME.include?("bin/rails server")

  is_cli_or_test = Rails.env.test? ||
                   defined?(Rails::Console) ||
                   File.basename($PROGRAM_NAME) == "rake"

  next unless is_server && !is_cli_or_test

  begin
    Seed::Global::Seeder.ensure_all!
  rescue StandardError => e
    Rails.logger.warn("[Seed] Global data check failed: #{e.class}: #{e.message}")
  end
end
