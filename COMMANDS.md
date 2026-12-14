rails new skyceer --database=postgresql --css=tailwind

rails generate authentication --omniauthable --passwordless --invitable

bin/dev
docker compose exec web bundle exec parallel_rspec -n 12 [paths]   # test env: reads config/credentials/test.key

RAILS_MASTER_KEY=$(cat config/credentials/test.key) docker compose -f docker-compose.seed-test.yml up --abort-on-container-exit --exit-code-from web --attach web

RAILS_MASTER_KEY=$(cat config/credentials/test.key) docker compose -f docker-compose.rspec-test.yml up --abort-on-container-exit --exit-code-from web --attach web

Seed::DemoService.run!          # dev/test only: wipe + demo users/companies + enrich
Seed::Global::Seeder.ensure_all! # idempotent global records (systems, payment catalogs)

bin/rubocop --autocorrect-all
EDITOR="code --wait" bin/rails credentials:edit
EDITOR="code --wait" bin/rails credentials:edit -e development
EDITOR="code --wait" bin/rails credentials:edit -e test
EDITOR="code --wait" bin/rails credentials:edit -e production
bin/check_env
