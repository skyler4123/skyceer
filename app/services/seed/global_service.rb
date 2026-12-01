# Global records every environment needs: the platform System rows (and their
# dedicated system companies) plus the payment-method catalogs. Idempotent and
# non-destructive — safe to run on every server boot.
#
# Demo users, demo companies, and enrich data are NOT global; they live in
# Seed::DemoService (development/test only).
class Seed::GlobalService
  def self.ensure_all!
    ActiveRecord::Base.transaction do
      lock_global_seed!
      Seed::Global::SystemService.ensure_all!
      Seed::Global::PaymentMethodService.ensure_all!
      Seed::Global::CompanyPaymentMethodService.ensure_all!
    end
    true
  end

  # Puma workers boot together; serialize the seed so two processes cannot race
  # on the unique System/PaymentMethod codes.
  def self.lock_global_seed!
    sql = ActiveRecord::Base.sanitize_sql_array(
      [ "SELECT pg_advisory_xact_lock(?)", SEED_GLOBAL_LOCK_KEY ]
    )
    ActiveRecord::Base.connection.execute(sql)
  end
  private_class_method :lock_global_seed!
end
