# Platform System rows and their dedicated system companies.
#
# Global seeding: runs in every environment through Seed::Global::Seeder.
# Idempotent — find_or_create_by! plus System#ensure_company! (which also heals
# a dangling company_id after a development reset wipes the company rows).
class Seed::Global::SystemService
  SYSTEMS = [
    { code: "system_global", name: "Global System", country: :global, currency: :usd },
    { code: "system_us",     name: "US System",     country: :us,     currency: :usd },
    { code: "system_vn",     name: "VN System",     country: :vn,     currency: :vnd }
  ].freeze

  def self.ensure_all!
    SYSTEMS.each do |attrs|
      System.find_or_create_by!(code: attrs[:code]) do |system|
        system.name = attrs[:name]
        system.balance_cents = 0
        system.country = attrs[:country]
        system.currency = attrs[:currency]
      end
    end

    System.find_each(&:ensure_company!)
    true
  end
end
