# Single source of truth for "is demo seeding allowed here?".
#
# Only development and test may create demo users, companies, and enrich data.
# Production and any other environment rely on Seed::Global::Seeder at boot.
class Seed::EnvironmentGuard
  ALLOWED_ENVIRONMENTS = %w[development test].freeze

  class Error < StandardError; end

  def self.allowed?(env: Rails.env)
    ALLOWED_ENVIRONMENTS.include?(env.to_s)
  end

  def self.ensure_allowed!(env: Rails.env)
    return true if allowed?(env: env)

    raise Error, "Demo seeding is development/test only (RAILS_ENV=#{env})."
  end
end
