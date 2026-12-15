# Entry point for global seeding: the platform System rows (and their dedicated
# system companies), the boot-provisioned staff accounts, plus the
# payment-method catalogs. Idempotent and non-destructive — safe to run on
# every server boot.
#
# Everything global lives under Seed::Global::*. Demo users, demo companies,
# and enrich data are NOT global; they live in Seed::DemoService (development/
# test only) and must not be called from this namespace.
class Seed::Global::Seeder
  def self.ensure_all!
    created_staff_users = []
    ActiveRecord::Base.transaction do
      lock_global_seed!
      Seed::Global::SystemService.ensure_all!
      created_staff_users = Seed::Global::StaffService.ensure_all!
      Seed::Global::PaymentMethodService.ensure_all!
      Seed::Global::CompanyPaymentMethodService.ensure_all!
    end
    # Outside the transaction (and deliver_later): boot runs before routes
    # exist in production, so invitation mail is never rendered here.
    Seed::Global::StaffService.deliver_invitations(created_staff_users)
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
