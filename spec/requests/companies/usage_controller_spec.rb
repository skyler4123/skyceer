# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Companies::UsageController", type: :request do
  let(:company) { create(:company, country: :us, currency: :usd) }
  let(:owner_user) { company.user }
  let(:wallet) { company.company_wallet }

  before do
    get sign_in_for_test_path(email: owner_user.email)
  end

  around do |example|
    original = ActionController::Base.allow_forgery_protection
    ActionController::Base.allow_forgery_protection = false
    example.run
    ActionController::Base.allow_forgery_protection = original
  end

  describe "GET /companies/:company_id/usage.json" do
    it "reports no resource logs by default and has no logging toggle payload" do
      get "/companies/#{company.id}/usage.json"

      body = JSON.parse(response.body)
      expect(body).not_to have_key("usage_logging")
      expect(body["resource_logs"]).to eq([])
      expect(body["storage_logs"]).to eq([])
    end

    def seed_storage_log!(date:, total_bytes:, excess_bytes:, credits_due:, credits_charged:, skip_reason: nil)
      CompanyStorageUsageLog.create!(
        company: company,
        usage_date: date,
        scan_index: 0,
        scanned_at: Time.zone.local(date.year, date.month, date.day, 3, 0, 0),
        total_bytes: total_bytes,
        free_tier_bytes: STORAGE_FREE_TIER_BYTES,
        excess_bytes: excess_bytes,
        credits_per_gb_per_day: STORAGE_CREDITS_PER_GB_PER_DAY,
        scans_per_day: 1,
        credits_due: credits_due,
        credits_charged: credits_charged,
        skip_reason: skip_reason
      )
    end

    it "returns storage history newest-first alongside resource logs" do
      seed_storage_log!(date: Date.new(2026, 12, 18), total_bytes: 510.megabytes,
        excess_bytes: 260.megabytes, credits_due: 25, credits_charged: 25)
      seed_storage_log!(date: Date.new(2026, 12, 19), total_bytes: 255.megabytes,
        excess_bytes: 5.megabytes, credits_due: 0, credits_charged: 0)

      get "/companies/#{company.id}/usage.json"

      body = JSON.parse(response.body)
      expect(body["resource_logs"]).to eq([])
      expect(body["storage_logs"].size).to eq(2)
      expect(body["storage_logs"].first).to include(
        "scanned_at" => Time.zone.local(2026, 12, 19, 3, 0, 0).iso8601,
        "total_bytes" => 255.megabytes,
        "excess_bytes" => 5.megabytes,
        "credits_due" => 0,
        "credits_charged" => 0,
        "skip_reason" => nil
      )
      expect(body["storage_logs"].second).to include(
        "scanned_at" => Time.zone.local(2026, 12, 18, 3, 0, 0).iso8601,
        "total_bytes" => 510.megabytes,
        "credits_charged" => 25
      )
    end

    it "limits storage history to the latest 30 scans" do
      35.times do |i|
        date = Date.new(2026, 12, 20) - i.days
        seed_storage_log!(date: date, total_bytes: 510.megabytes,
          excess_bytes: 260.megabytes, credits_due: 25, credits_charged: 25)
      end

      get "/companies/#{company.id}/usage.json"

      logs = JSON.parse(response.body)["storage_logs"]
      expect(logs.size).to eq(30)
      expect(logs.first["scanned_at"]).to eq(Time.zone.local(2026, 12, 20, 3, 0, 0).iso8601)
    end

    it "includes the active plan balance and expiry in the wallet" do
      plan = create(:company_subscription, :active, company: company)
      wallet.add_to!(balance: :subscription, amount: plan.credit_amount)

      get "/companies/#{company.id}/usage.json"

      body = JSON.parse(response.body)
      expect(body.dig("wallet", "subscription_credit_balance")).to eq(600_000)
      expect(body.dig("wallet", "subscription_expires_at")).to be_present
      expect(body.dig("wallet", "subscription_plan_code")).to eq("monthly")
    end

    it "returns settled resource logs newest-first, always on" do
      # Discard setup pending (owner employee from company creation), then
      # charge + settle a known batch.
      CompanyCreditDeduction::ResourceUsageService::CHARGEABLE_TYPES.each { |t| wallet.claim_resource_usage!(t) }
      wallet.refresh_resource_pending_membership
      CompanyCreditDeduction::ResourceUsageService.charge(company: company, resource_type: :employee)
      CompanyCreditDeduction::ResourceUsageService.charge(company: company, resource_type: :employee)
      CompanyCreditDeduction::ResourceUsageService.charge(company: company, resource_type: :customer)

      get "/companies/#{company.id}/usage.json"
      expect(JSON.parse(response.body)["resource_logs"]).to eq([])

      CompanyResourceUsageSettlementJob.perform_now

      get "/companies/#{company.id}/usage.json"

      body = JSON.parse(response.body)
      logs = body["resource_logs"]
      expect(logs.size).to eq(1)
      expect(logs.first).to include(
        "action_type" => "resource_usage",
        "change_amount" => -250,
        "description" => "Resource usage settlement"
      )
      expect(logs.first["balance_after"]).to eq(wallet.reload.total_credit_balance)
      expect(logs.first["metadata"]).to eq(
        "breakdown" => {
          "employee" => { "credits" => 200, "count" => 2 },
          "customer" => { "credits" => 50, "count" => 1 }
        },
        "total_credits" => 250
      )
      expect(logs.first["created_at"]).to be_present
    end

    it "still returns legacy per-type rows with empty metadata" do
      CompanyUsageLog.create!(
        company: company, company_wallet: wallet,
        action_type: "employee", change_amount: -100, balance_after: 999_900,
        description: "Employee ×1 created"
      )

      get "/companies/#{company.id}/usage.json"

      logs = JSON.parse(response.body)["resource_logs"]
      expect(logs.size).to eq(1)
      expect(logs.first).to include(
        "action_type" => "employee",
        "change_amount" => -100,
        "balance_after" => 999_900,
        "description" => "Employee ×1 created"
      )
      expect(logs.first["metadata"]).to eq({})
    end

    it "does not route the removed logging toggle endpoints" do
      post "/companies/#{company.id}/usage/enable_logging"

      expect(response).to have_http_status(:not_found)
    end
  end
end
