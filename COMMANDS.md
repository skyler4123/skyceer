rails new myapp --database=postgresql --css=tailwind

rails generate authentication --omniauthable --passwordless --invitable

docker compose up -d
RAILS_MASTER_KEY=$(cat config/master.key) docker compose up -d

RAILS_MASTER_KEY=$(cat config/master.key) docker compose -f docker-compose.seed-test.yml up --abort-on-container-exit --exit-code-from web --attach web

RAILS_MASTER_KEY=$(cat config/master.key) docker compose -f docker-compose.rspec-test.yml up --abort-on-container-exit --exit-code-from web --attach web

Seed::DemoService.run!          # dev/test only: wipe + demo users/companies + enrich
Seed::Global::Seeder.ensure_all! # idempotent global records (systems, payment catalogs)

bin/rubocop --autocorrect-all
EDITOR="code --wait" bin/rails credentials:edit
EDITOR="code --wait" bin/rails credentials:edit -e development
EDITOR="code --wait" bin/rails credentials:edit -e test
EDITOR="code --wait" bin/rails credentials:edit -e production
bin/check_env

# Storage migration campaign (docs/STORAGE.md §10) — set
# SYNC_TARGET_STORAGE_ENABLE=true + TARGET_STORAGE in
# config/initializers/constants_<env>.rb, deploy/restart web+job,
# then in bin/rails console:
campaign = StorageCampaign.create!(source_service: "amazon", target_service: "local")
campaign.start!
campaign.pause! / campaign.resume!
campaign.reset_failed_replicas!
campaign.begin_verification!
StorageCampaigns::AuditJob.perform_now(campaign.id)
campaign.begin_promotion!
StorageCampaigns::PromoteJob.perform_now(campaign.id)
# deploy with config.active_storage.service = :local and SYNC_TARGET_STORAGE_ENABLE=false in constants_<env>.rb, then:
campaign.mark_promoted!
StorageCampaigns::PurgeJob.perform_now(campaign.id)    # after soak
StorageCampaigns::RollbackJob.perform_now(campaign.id) # rollback during soak
campaign.cancel!                                       # abort before promotion
campaign.replica_counts
