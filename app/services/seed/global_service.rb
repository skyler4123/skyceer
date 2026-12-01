# Global records every environment needs: the platform System rows (and their
# dedicated system companies) plus the payment-method catalogs. Idempotent and
# non-destructive — safe to run on every server boot.
#
# Demo users, demo companies, and enrich data are NOT global; they live in
# Seed::DemoService (development/test only).
class Seed::GlobalService
  SYSTEMS = [
    { code: "system_global", name: "Global System", country: :global, currency: :usd },
    { code: "system_us",     name: "US System",     country: :us,     currency: :usd },
    { code: "system_vn",     name: "VN System",     country: :vn,     currency: :vnd }
  ].freeze

  def self.ensure_all!
    ActiveRecord::Base.transaction do
      lock_global_seed!
      ensure_systems!
      System.find_each(&:ensure_company!)
      Seed::PaymentMethodService.create
      Seed::CompanyPaymentMethodService.create
    end
    true
  end

  def self.ensure_systems!
    SYSTEMS.each do |attrs|
      System.find_or_create_by!(code: attrs[:code]) do |system|
        system.name = attrs[:name]
        system.balance_cents = 0
        system.country = attrs[:country]
        system.currency = attrs[:currency]
      end
    end
  end
  private_class_method :ensure_systems!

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
