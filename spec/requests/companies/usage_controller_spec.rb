# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Companies::UsageController usage logging", type: :request do
  include ActiveSupport::Testing::TimeHelpers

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
    it "reports usage logging as inactive with no logs by default" do
      get "/companies/#{company.id}/usage.json"

      body = JSON.parse(response.body)
      expect(body["usage_logging"]).to include(
        "active" => false,
        "until" => nil,
        "seconds_remaining" => 0
      )
      expect(body["usage_logs"]).to eq([])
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

    it "returns storage history newest-first even while usage logging is inactive" do
      seed_storage_log!(date: Date.new(2026, 12, 18), total_bytes: 510.megabytes,
        excess_bytes: 260.megabytes, credits_due: 25, credits_charged: 25)
      seed_storage_log!(date: Date.new(2026, 12, 19), total_bytes: 255.megabytes,
        excess_bytes: 5.megabytes, credits_due: 0, credits_charged: 0)

      get "/companies/#{company.id}/usage.json"

      body = JSON.parse(response.body)
      expect(body["usage_logs"]).to eq([])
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

    it "returns window logs only while logging is active" do
      wallet.enable_usage_logging!
      wallet.add_to!(balance: :main, amount: 40, description: "seed", action_type: "top_up")
      wallet.disable_usage_logging!

      get "/companies/#{company.id}/usage.json"
      expect(JSON.parse(response.body)["usage_logs"]).to eq([])

      wallet.enable_usage_logging!
      wallet.add_to!(balance: :promo, amount: 7, description: "grant", action_type: "top_up")

      get "/companies/#{company.id}/usage.json"

      body = JSON.parse(response.body)
      expect(body["usage_logging"]["active"]).to be true
      logs = body["usage_logs"]
      expect(logs.size).to eq(1)
      expect(logs.first).to include(
        "action_type" => "top_up",
        "change_amount" => 7,
        "description" => "grant"
      )
      expect(logs.first["balance_after"]).to eq(wallet.reload.total_credit_balance)
    end
  end

  describe "POST /companies/:company_id/usage/enable_logging" do
    it "activates the logging window" do
      post "/companies/#{company.id}/usage/enable_logging"

      expect(response).to have_http_status(:ok)
      expect(wallet.reload.usage_logging_active?).to be true

      body = JSON.parse(response.body)
      expect(body["message"]).to be_present
      expect(body["usage_logging"]["active"]).to be true
    end

    it "extends the window when already active" do
      travel_to(Time.zone.local(2026, 8, 24, 10, 0, 0)) do
        wallet.enable_usage_logging!
        first_until = wallet.reload.usage_logging_until

        travel(1.minute)
        post "/companies/#{company.id}/usage/enable_logging"

        expect(wallet.reload.usage_logging_until).to be > first_until
      end
    end

    it "returns unprocessable content when the wallet is missing" do
      wallet.destroy!

      post "/companies/#{company.id}/usage/enable_logging"

      expect(response).to have_http_status(:unprocessable_content)
      expect(JSON.parse(response.body)["errors"]).to be_present
    end

    it "returns forbidden when the employee cannot update the wallet" do
      allow_any_instance_of(Employee).to receive(:can?).with(:update, CompanyWallet).and_return(false)

      post "/companies/#{company.id}/usage/enable_logging.json"

      expect(response).to have_http_status(:forbidden)
      expect(JSON.parse(response.body)["errors"]).to be_present
    end
  end

  describe "POST /companies/:company_id/usage/disable_logging" do
    it "clears the logging window" do
      wallet.enable_usage_logging!

      post "/companies/#{company.id}/usage/disable_logging"

      expect(response).to have_http_status(:ok)
      expect(wallet.reload.usage_logging_active?).to be false
      expect(JSON.parse(response.body)["usage_logging"]["active"]).to be false
    end
  end
end
