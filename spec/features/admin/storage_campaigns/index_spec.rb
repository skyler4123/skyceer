# frozen_string_literal: true

require "rails_helper"

RSpec.feature "Admin::StorageCampaigns", type: :feature, js: true do
  let(:admin) { create(:user, :admin) }
  let(:company_owner) { create(:user, :company_owner) }

  scenario "admin sees the current provider and the empty state without a campaign" do
    sign_in(admin)

    visit admin_storage_campaigns_path

    expect(page).to have_content("Storage Sync", wait: 10)
    expect(page).to have_content("Current storage provider")
    expect(page).to have_content("Deployment sync switch")
    expect(page).to have_content("No storage migration yet.")
    expect(page).to have_link("Storage Sync", href: admin_storage_campaigns_path)
  end

  scenario "admin observes an active campaign with progress and a failed copy" do
    company = create(:company, name: "Acme Observe")
    folder = Folder.create!(company: company, name: "Bucket-A")
    stored_file = create_campaign_stored_file(company: company, folder: folder, name: "private-name.pdf")
    other_file = create_campaign_stored_file(company: company, folder: folder, name: "other.pdf")
    campaign = create(:storage_campaign, :backfilling,
                      snapshot_total_files: 2, snapshot_total_bytes: stored_file.file_size * 2)
    build_campaign_replica(campaign: campaign, stored_file: stored_file, status: :verified)
    failed = build_campaign_replica(campaign: campaign, stored_file: other_file, status: :failed)
    failed.update!(attempts: 5, last_error: "RuntimeError: boom", last_attempt_at: 1.minute.ago)

    sign_in(admin)
    visit admin_storage_campaigns_path

    expect(page).to have_css("[data-storage-campaign='active']", wait: 10)
    expect(page).to have_content("test → test_backup")
    expect(page).to have_content("Backfilling")
    expect(page).to have_content("50% · 1 / 2")
    # Test boot has the deployment switch off (defaults), so the page warns.
    expect(page).to have_content("Deployment sync is off or targets a different storage")
    expect(page).to have_content("Failed copies")
    expect(page).to have_content("Acme Observe")
    expect(page).to have_content("RuntimeError: boom")
    expect(page).not_to have_content("private-name.pdf")
    expect(page).not_to have_content(stored_file.file.blob.key)

    click_button "Refresh"
    expect(page).to have_css("[data-storage-campaign='active']", wait: 10)
  end

  scenario "admin creates a campaign from the panel and starts it" do
    enable_storage_sync!
    sign_in(admin)

    visit admin_storage_campaigns_path

    expect(page).to have_content("New migration campaign", wait: 10)
    select "test_backup · Disk", from: "storage-campaign-target"
    click_button "Create campaign"

    expect(page).to have_css("[data-storage-campaign='active']", wait: 10)
    expect(page).to have_content("test → test_backup")
    expect(page).to have_content("Pending")
    expect(page).to have_content("A campaign is already active.")

    click_button "Start"

    expect(page).to have_content("Backfilling", wait: 10)
    expect(page).to have_button("Pause")
    expect(page).not_to have_content("Deployment sync is off")
  end

  scenario "admin cancels a campaign through the two-step confirm" do
    create(:storage_campaign, :backfilling)
    sign_in(admin)

    visit admin_storage_campaigns_path

    expect(page).to have_css("[data-storage-campaign='active']", wait: 10)
    click_button "Cancel"
    expect(page).to have_content("Cancel this campaign?")

    click_button "Yes, cancel campaign"

    expect(page).to have_content("Cancelled", wait: 10)
    expect(page).to have_content("New migration campaign")
  end

  scenario "admin can retry and re-audit after an audit mismatch in verifying" do
    company = create(:company, name: "Acme Verify")
    folder = Folder.create!(company: company, name: "Bucket-A")
    stored_file = create_campaign_stored_file(company: company, folder: folder, name: "doc.pdf")
    campaign = create(:storage_campaign, status: :verifying, audited_at: Time.current, audit_mismatch_count: 1)
    failed = build_campaign_replica(campaign: campaign, stored_file: stored_file, status: :failed)
    failed.update!(attempts: 5, last_error: "audit: target copy missing", last_attempt_at: 1.minute.ago)

    sign_in(admin)
    visit admin_storage_campaigns_path

    expect(page).to have_css("[data-storage-campaign='active']", wait: 10)
    expect(page).to have_content(/audit mismatches/i)
    expect(page).to have_button("Retry failed copies")
    expect(page).to have_button("Run audit")
    expect(page).to have_button("Begin promotion", disabled: true)
  end

  scenario "non-admin user is redirected to root" do
    sign_in(company_owner)

    visit admin_storage_campaigns_path

    expect(page).to have_current_path(root_path, wait: 5)
  end
end
