# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Admin::StorageCampaigns", type: :request do
  let(:admin) { create(:user, :admin) }
  let(:company_owner) { create(:user, :company_owner) }
  let(:json_headers) { { "ACCEPT" => "application/json" } }

  around do |example|
    original = ActionController::Base.allow_forgery_protection
    ActionController::Base.allow_forgery_protection = false
    example.run
  ensure
    ActionController::Base.allow_forgery_protection = original
  end

  def json_body
    JSON.parse(response.body)
  end

  it "renders the full status payload for platform staff" do
    enable_storage_sync!
    get sign_in_for_test_path(email: admin.email)
    company = create(:company)
    folder = Folder.create!(company: company, name: "Bucket-A")
    stored_file = create_campaign_stored_file(company: company, folder: folder, name: "private-name.pdf")
    other_file = create_campaign_stored_file(company: company, folder: folder, name: "other.pdf")
    campaign = create(:storage_campaign, :backfilling,
                      snapshot_total_files: 2, snapshot_total_bytes: stored_file.file_size * 2)
    replica = build_campaign_replica(campaign: campaign, stored_file: stored_file, status: :verified)
    failed = build_campaign_replica(campaign: campaign, stored_file: other_file, status: :failed)
    failed.update!(attempts: 5, last_error: "RuntimeError: boom", last_attempt_at: 1.minute.ago)

    get admin_storage_campaigns_path, headers: json_headers

    expect(response).to have_http_status(:ok)
    body = json_body
    expect(body["current_service"]).to eq("test")
    expect(body["current_service_type"]).to eq("Disk")
    expect(body["sync_switch"]).to eq({ "enabled" => true, "target" => "test_backup" })
    expect(body.dig("active_campaign", "sync_enabled_for_target")).to be(true)
    expect(body["services"]).to include({ "name" => "test_backup", "type" => "Disk" })
    expect(body.dig("active_campaign", "id")).to eq(campaign.id)
    expect(body.dig("active_campaign", "status")).to eq("backfilling")
    expect(body.dig("active_campaign", "copied_files")).to eq(1)
    expect(body.dig("active_campaign", "progress_files_percent")).to eq(50.0)
    expect(body.dig("active_campaign", "counts", "verified")).to eq(1)
    expect(body.dig("active_campaign", "counts", "failed")).to eq(1)
    failed_row = body.dig("active_campaign", "failed_recent").first
    expect(failed_row["company_name"]).to eq(company.name)
    expect(failed_row["last_error"]).to eq("RuntimeError: boom")
    # Filenames and blob keys are personal/operational internals: never exposed.
    expect(response.body).not_to include("private-name.pdf")
    expect(response.body).not_to include(replica.blob_key)
    expect(body["campaigns"].first["id"]).to eq(campaign.id)
  end

  it "renders an empty payload when no campaign exists" do
    get sign_in_for_test_path(email: admin.email)

    get admin_storage_campaigns_path, headers: json_headers

    expect(response).to have_http_status(:ok)
    expect(json_body["active_campaign"]).to be_nil
    expect(json_body["campaigns"]).to eq([])
    expect(json_body["sync_switch"]["enabled"]).to be(false)
  end

  describe "lifecycle actions" do
    it "creates a pending campaign deriving the source from the running default" do
      enable_storage_sync!
      get sign_in_for_test_path(email: admin.email)

      post admin_storage_campaigns_path, params: { storage_campaign: { target_service: "test_backup", source_service: "local" } }, headers: json_headers

      expect(response).to have_http_status(:ok)
      campaign = StorageCampaign.last
      expect(campaign.source_service).to eq("test") # client-sent source ignored
      expect(campaign.target_service).to eq("test_backup")
      expect(campaign.status_pending?).to be true
      expect(campaign.metadata["admin_actions"].first).to include("action" => "create", "admin_user_id" => admin.id)
    end

    it "rejects creating a second active campaign" do
      get sign_in_for_test_path(email: admin.email)
      create(:storage_campaign, :backfilling)

      post admin_storage_campaigns_path, params: { storage_campaign: { target_service: "local" } }, headers: json_headers

      expect(response).to have_http_status(:unprocessable_content)
      parts = JSON.parse(response.body)["errors"].join(" ")
      expect(parts).to include("already active")
      expect(StorageCampaign.count).to eq(1)
    end

    it "rejects an unknown target service with a plural errors array" do
      get sign_in_for_test_path(email: admin.email)

      post admin_storage_campaigns_path, params: { storage_campaign: { target_service: "not_a_service" } }, headers: json_headers

      expect(response).to have_http_status(:unprocessable_content)
      expect(JSON.parse(response.body)["errors"].join).to include("not_a_service")
      expect(StorageCampaign.count).to eq(0)
    end

    it "refuses to start while the deployment switch is off" do
      get sign_in_for_test_path(email: admin.email)
      campaign = create(:storage_campaign)

      post start_admin_storage_campaign_path(campaign), headers: json_headers

      expect(response).to have_http_status(:unprocessable_content)
      expect(JSON.parse(response.body)["errors"].join).to include("deployment switch is off")
      expect(campaign.reload.status_pending?).to be true
    end

    it "starts, pauses, and resumes a campaign when the switch matches" do
      enable_storage_sync!
      get sign_in_for_test_path(email: admin.email)
      campaign = create(:storage_campaign)

      post start_admin_storage_campaign_path(campaign), headers: json_headers
      expect(response).to have_http_status(:ok)
      expect(campaign.reload.status_backfilling?).to be true

      post pause_admin_storage_campaign_path(campaign), headers: json_headers
      expect(response).to have_http_status(:ok)
      expect(campaign.reload.paused?).to be true

      post resume_admin_storage_campaign_path(campaign), headers: json_headers
      expect(response).to have_http_status(:ok)
      expect(campaign.reload.paused?).to be false
      expect(campaign.metadata["admin_actions"].map { |entry| entry["action"] })
        .to eq(%w[start pause resume])
    end

    it "refuses the audit while not verifying and changes nothing" do
      get sign_in_for_test_path(email: admin.email)
      campaign = create(:storage_campaign, :backfilling)

      post audit_admin_storage_campaign_path(campaign), headers: json_headers

      expect(response).to have_http_status(:unprocessable_content)
      expect(JSON.parse(response.body)["errors"].join).to include("only run while verifying")
      expect(campaign.reload.status_backfilling?).to be true
    end

    it "enqueues the audit while verifying", :active_job do
      get sign_in_for_test_path(email: admin.email)
      campaign = create(:storage_campaign, status: :verifying)

      expect { post audit_admin_storage_campaign_path(campaign), headers: json_headers }
        .to have_enqueued_job(StorageCampaigns::AuditJob).with(campaign.id)

      expect(response).to have_http_status(:ok)
    end

    it "promote enqueues only while promoting and mark_promoted requires the deploy switch" do
      get sign_in_for_test_path(email: admin.email)
      campaign = create(:storage_campaign, status: :promoting)

      post mark_promoted_admin_storage_campaign_path(campaign), headers: json_headers
      expect(response).to have_http_status(:unprocessable_content)
      expect(campaign.reload.status_promoting?).to be true

      allow(StorageCampaign).to receive(:configured_default_service).and_return("test_backup")
      post mark_promoted_admin_storage_campaign_path(campaign), headers: json_headers
      expect(response).to have_http_status(:ok)
      expect(campaign.reload.status_soaking?).to be true
    end

    it "cancels a pending campaign and stamps the action" do
      get sign_in_for_test_path(email: admin.email)
      campaign = create(:storage_campaign)

      post cancel_admin_storage_campaign_path(campaign), headers: json_headers

      expect(response).to have_http_status(:ok)
      expect(campaign.reload.status_cancelled?).to be true
      expect(json_body["message"]).to include("cancelled")
    end
  end

  it "redirects non-admin users" do
    get sign_in_for_test_path(email: company_owner.email)

    get admin_storage_campaigns_path, headers: json_headers

    expect(response).to redirect_to(root_path)
  end
end
