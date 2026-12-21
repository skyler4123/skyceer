# frozen_string_literal: true

require "rails_helper"

# Credit OUT has exactly two paths (docs/CREDIT_DEDUCTION.md):
#   1. Storage Usage — CounterUsageJob → Storage::CounterService →
#      CompanyCreditDeduction::StorageUsageService (live daily deduction).
#   2. Resource Usage settlement — CompanyResourceUsageSettlementJob →
#      CompanyCreditDeduction::ResourceSettlementService → BaseService.deduct_amount.
# Resource charges themselves are pending-counter increments created by model
# after_commit callbacks on ANY creation path (controllers, jobs, seeds,
# imports) — creating a record is not "deducting", settling is. Imports bulk
# charge once per run through ResourceUsageService only.
# This mechanical guard keeps any other job/import/seed from quietly moving
# wallet balances.
RSpec.describe "Credit deduction boundary" do
  DEDUCTION_MARKERS = /CompanyCreditDeduction|deduct_company_credits_for|record_credit_usage!/
  PLAN_WRITE_OFF_MARKERS = /expire_subscription_credits!|auto_balance_subscription!/

  def offending_files(glob)
    Dir[Rails.root.join(glob)].select { |path| File.read(path).match?(DEDUCTION_MARKERS) }
  end

  it "is never called from background jobs except the two allowlisted chains" do
    offenders = Dir[Rails.root.join("app/jobs/**/*.rb")]
      .reject { |path| path.end_with?("app/jobs/counter_usage_job.rb") }
      .reject { |path| path.end_with?("app/jobs/company_resource_usage_settlement_job.rb") }
      .select { |path| File.read(path).match?(DEDUCTION_MARKERS) }

    expect(offenders).to be_empty
  end

  it "allows CounterUsageJob as the only job referencing the storage counter" do
    offenders = Dir[Rails.root.join("app/jobs/**/*.rb")]
      .reject { |path| path.end_with?("app/jobs/counter_usage_job.rb") }
      .select { |path| File.read(path).include?("Storage::CounterService") }

    expect(offenders).to be_empty
  end

  it "allows the settlement job as the only job referencing the settlement service" do
    offenders = Dir[Rails.root.join("app/jobs/**/*.rb")]
      .reject { |path| path.end_with?("app/jobs/company_resource_usage_settlement_job.rb") }
      .select { |path| File.read(path).include?("CompanyCreditDeduction::ResourceSettlementService") }

    expect(offenders).to be_empty
  end

  it "allows Storage::CounterService as the only caller of the storage deduction service" do
    offenders = Dir[Rails.root.join("app/services/**/*.rb")]
      .reject { |path| path.include?("app/services/company_credit_deduction/") }
      .reject { |path| path.end_with?("app/services/storage/counter_service.rb") }
      .select { |path| File.read(path).include?("CompanyCreditDeduction::StorageUsageService") }

    expect(offenders).to be_empty
  end

  it "allows ResourceSettlementService as the only settlement caller outside the deduction namespace" do
    offenders = Dir[Rails.root.join("app/services/**/*.rb")]
      .reject { |path| path.include?("app/services/company_credit_deduction/") }
      .select { |path| File.read(path).include?("CompanyCreditDeduction::ResourceSettlementService") }

    expect(offenders).to be_empty
  end

  it "imports may only bulk-charge through ResourceUsageService, never deduct" do
    offenders = Dir[Rails.root.join("app/services/imports/**/*.rb")]
      .reject { |path| path.end_with?("app/services/imports/run_service.rb") }
      .select { |path| File.read(path).match?(DEDUCTION_MARKERS) }

    expect(offenders).to be_empty

    run_service = File.read(Rails.root.join("app/services/imports/run_service.rb"))
    expect(run_service).to include("CompanyCreditDeduction::ResourceUsageService")
    expect(run_service).not_to match(/BaseService|ResourceSettlementService|StorageUsageService|deduct_from!|record_credit_usage!/)
  end

  it "seed services never call the deduction services directly (their record creates charge pending via callback)" do
    offenders = Dir[Rails.root.join("app/services/seed/**/*.rb")].select do |path|
      File.read(path).match?(/CompanyCreditDeduction|deduct_from!|#{PLAN_WRITE_OFF_MARKERS}/)
    end

    expect(offenders).to be_empty
  end

  it "only the subscription services may write off plan credits" do
    offenders = Dir[Rails.root.join("app/services/**/*.rb")].reject do |path|
      path.include?("app/services/company_subscriptions/")
    end.select { |path| File.read(path).match?(PLAN_WRITE_OFF_MARKERS) }

    expect(offenders).to be_empty
  end

  it "keeps plan write-offs out of background jobs and imports" do
    expect(Dir[Rails.root.join("app/jobs/**/*.rb")].select { |path| File.read(path).match?(PLAN_WRITE_OFF_MARKERS) }).to be_empty
    expect(Dir[Rails.root.join("app/services/imports/**/*.rb")].select { |path| File.read(path).match?(PLAN_WRITE_OFF_MARKERS) }).to be_empty
  end
end
