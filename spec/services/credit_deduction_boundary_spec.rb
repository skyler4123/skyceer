# frozen_string_literal: true

require "rails_helper"

# Credit deduction is controller-only. Background jobs are free-credit: they may
# process suspended companies, grant credits, and drain usage counters, but must
# never call the deduction service or record usage. This mechanical guard keeps a
# future job/import from quietly charging a company.
#
# Sole exception (docs/CREDIT_DEDUCTION.md): CounterUsageJob counts stored
# bytes and deducts storage rent through Storage::CounterService →
# CompanyCreditDeduction::StorageUsageService. The two examples at the bottom
# allowlist exactly that chain — no other job or service may join it.
RSpec.describe "Credit deduction boundary" do
  DEDUCTION_MARKERS = /CompanyCreditDeduction|deduct_company_credits_for|record_credit_usage!/
  PLAN_WRITE_OFF_MARKERS = /expire_subscription_credits!|auto_balance_subscription!/

  def offending_files(glob)
    Dir[Rails.root.join(glob)].select { |path| File.read(path).match?(DEDUCTION_MARKERS) }
  end

  it "is never called from background jobs" do
    expect(offending_files("app/jobs/**/*.rb")).to be_empty
  end

  it "is never called from import code" do
    expect(offending_files("app/services/imports/**/*.rb")).to be_empty
  end

  it "is never called from seed services (seeds may meter demo usage, never deduct)" do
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

  it "allows CounterUsageJob as the only job referencing the storage counter" do
    offenders = Dir[Rails.root.join("app/jobs/**/*.rb")]
      .reject { |path| path.end_with?("app/jobs/counter_usage_job.rb") }
      .select { |path| File.read(path).include?("Storage::CounterService") }

    expect(offenders).to be_empty
  end

  it "allows Storage::CounterService as the only caller of the storage deduction service" do
    offenders = Dir[Rails.root.join("app/services/**/*.rb")]
      .reject { |path| path.include?("app/services/company_credit_deduction/") }
      .reject { |path| path.end_with?("app/services/storage/counter_service.rb") }
      .select { |path| File.read(path).include?("CompanyCreditDeduction::StorageUsageService") }

    expect(offenders).to be_empty
  end
end
