# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Admin::PurgeUsers", type: :request do
  let(:admin) { create(:user, :admin) }
  let(:company) { create(:company) }
  let(:target_user) { create(:user) }

  around do |example|
    original = ActionController::Base.allow_forgery_protection
    ActionController::Base.allow_forgery_protection = false
    example.run
  ensure
    ActionController::Base.allow_forgery_protection = original
  end

  def schedule!(user: target_user)
    Users::AccountErasureService.schedule(user: user)
  end

  describe "GET /admin/purge_users" do
    before { get sign_in_for_test_path(email: admin.email) }

    it "lists the active queue by default with counts and pagination" do
      pending_purge = schedule!(user: target_user)
      completed_user = create(:user)
      completed_purge = schedule!(user: completed_user)
      Users::AccountErasureService.purge(purge_user: completed_purge)

      get "/admin/purge_users", headers: { "ACCEPT" => "application/json" }

      expect(response).to have_http_status(:ok)
      body = JSON.parse(response.body)
      ids = body["purge_users"].map { |row| row["id"] }
      expect(ids).to include(pending_purge.id)
      expect(ids).not_to include(completed_purge.id)
      expect(body["counts"]).to include("pending" => 1, "processing" => 0, "dead_letter" => 0, "completed" => 1, "cancelled" => 0)
      expect(body["pagination"]).to be_present

      row = body["purge_users"].find { |r| r["id"] == pending_purge.id }
      expect(row["user_email"]).to eq(target_user.email)
      expect(row["user_name"]).to eq(target_user.name)
      expect(row["status"]).to eq("pending")
      expect(row["grace_period_days"]).to eq(ACCOUNT_DELETION_GRACE_DAYS)
      expect(row["purge_at"]).to be_present
      expect(row["attempts"]).to eq(0)
    end

    it "filters by status" do
      pending_purge = schedule!(user: target_user)
      dead = PurgeUser.create!(user: create(:user), status: :dead_letter, attempts: 5, last_error: "boom")

      get "/admin/purge_users", params: { status: "dead_letter" }, headers: { "ACCEPT" => "application/json" }

      ids = JSON.parse(response.body)["purge_users"].map { |row| row["id"] }
      expect(ids).to eq([ dead.id ])
      expect(ids).not_to include(pending_purge.id)
    end

    it "shows an opaque user id after the user was purged" do
      purge = schedule!
      Users::AccountErasureService.purge(purge_user: purge)

      get "/admin/purge_users", params: { status: "completed" }, headers: { "ACCEPT" => "application/json" }

      row = JSON.parse(response.body)["purge_users"].find { |r| r["id"] == purge.id }
      expect(row["user_email"]).to be_nil
      expect(row["user_id"]).to eq(target_user.id)
    end
  end

  describe "POST cancel" do
    before { get sign_in_for_test_path(email: admin.email) }

    it "cancels a pending purge and stamps the audit entry" do
      purge = schedule!

      post "/admin/purge_users/#{purge.id}/cancel", headers: { "ACCEPT" => "application/json" }

      expect(response).to have_http_status(:ok)
      expect(purge.reload.status_cancelled?).to be(true)
      action = purge.metadata["admin_actions"].last
      expect(action["action"]).to eq("cancel")
      expect(action["admin_user_id"]).to eq(admin.id)
    end

    it "rejects cancelling a completed purge with no side effects" do
      purge = schedule!
      purge.update!(status: :completed)

      post "/admin/purge_users/#{purge.id}/cancel", headers: { "ACCEPT" => "application/json" }

      expect(response).to have_http_status(:unprocessable_content)
      expect(JSON.parse(response.body)["errors"]).to be_present
      expect(purge.reload.status_completed?).to be(true)
    end

    it "rejects cancelling after the deadline" do
      purge = schedule!
      purge.update!(purge_at: 1.hour.ago)

      post "/admin/purge_users/#{purge.id}/cancel", headers: { "ACCEPT" => "application/json" }

      expect(response).to have_http_status(:unprocessable_content)
      expect(purge.reload.status_pending?).to be(true)
    end
  end

  describe "POST purge_now" do
    before { get sign_in_for_test_path(email: admin.email) }

    it "claims the row and enqueues the purge job", :active_job do
      purge = schedule!

      expect {
        post "/admin/purge_users/#{purge.id}/purge_now", headers: { "ACCEPT" => "application/json" }
      }.to have_enqueued_job(PurgeUserJob).with(purge.id).exactly(:once)

      expect(response).to have_http_status(:ok)
      expect(purge.reload.status_processing?).to be(true)
      expect(purge.metadata["admin_actions"].last["action"]).to eq("purge_now")
    end

    it "rejects purging a cancelled row", :active_job do
      purge = PurgeUser.create!(user: target_user, status: :cancelled)

      expect {
        post "/admin/purge_users/#{purge.id}/purge_now", headers: { "ACCEPT" => "application/json" }
      }.not_to have_enqueued_job(PurgeUserJob)

      expect(response).to have_http_status(:unprocessable_content)
      expect(purge.reload.status_cancelled?).to be(true)
    end
  end

  describe "POST retry" do
    before { get sign_in_for_test_path(email: admin.email) }

    it "resets a dead-letter row and enqueues the purge job", :active_job do
      purge = PurgeUser.create!(user: target_user, status: :dead_letter, attempts: 5, last_error: "boom", next_attempt_at: 1.day.from_now)

      expect {
        post "/admin/purge_users/#{purge.id}/retry", headers: { "ACCEPT" => "application/json" }
      }.to have_enqueued_job(PurgeUserJob).with(purge.id).exactly(:once)

      expect(response).to have_http_status(:ok)
      purge.reload
      expect(purge.status_processing?).to be(true)
      expect(purge.attempts).to eq(0)
      expect(purge.next_attempt_at).to be_nil
      expect(purge.last_error).to eq("boom")
      expect(purge.metadata["admin_actions"].last["action"]).to eq("retry")
    end

    it "rejects retrying a fresh pending row" do
      purge = schedule!

      post "/admin/purge_users/#{purge.id}/retry", headers: { "ACCEPT" => "application/json" }

      expect(response).to have_http_status(:unprocessable_content)
      expect(purge.reload.status_pending?).to be(true)
      expect(purge.attempts).to eq(0)
    end
  end

  describe "access gate" do
    it "redirects non-admin users to root" do
      get sign_in_for_test_path(email: target_user.email)

      get "/admin/purge_users"

      expect(response).to redirect_to(root_path)
    end
  end
end
