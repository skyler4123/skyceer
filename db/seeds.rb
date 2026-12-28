# Seeding is a development/test tool. Production global records are ensured at
# server boot by config/initializers/seeding.rb (Seed::Global::Seeder); db:seed
# never runs there.
#
# Production returns early so db:prepare on a fresh production database
# (the Docker entrypoint) succeeds without demo seeding; the boot check
# owns production global records. Explicit demo seeding is bin/seed.
return if Rails.env.production?

Seed::EnvironmentGuard.ensure_allowed!
Seed::DemoService.run!
