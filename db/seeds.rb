# Seeding is a development/test tool. Production global records are ensured at
# server boot by config/initializers/seeding.rb (Seed::Global::Seeder); db:seed
# never runs there.
#
# SKIP_DB_SEED=true skips this file entirely (the rspec container sets it).
return if SKIP_DB_SEED

Seed::EnvironmentGuard.ensure_allowed!
Seed::DemoService.run!
