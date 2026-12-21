# frozen_string_literal: true

# CompanyCreditDeduction::StorageUsageService — deducts one storage scan's
# credits at an explicit cost computed by Storage::CounterService.
#
# Unlike Resource Usage (flat RESOURCE_USAGE_RATES per create), the cost is
# not a flat rate: it is the floored per-GB amount for the bytes above the
# free tier in that scan. The deduction core (plan → promo → main,
# negative-main allowed) and usage metering are inherited from BaseService
# unchanged.
#
# BOUNDARY (docs/CREDIT_DEDUCTION.md): this service's only caller is
# Storage::CounterService, driven by CounterUsageJob — one of the two
# deduction paths (the other is ResourceSettlementService), allowed because
# stored bytes are passive state the company owns, not an action the system
# performed.
module CompanyCreditDeduction
  class StorageUsageService < BaseService
    def initialize(company:, cost:, **kwargs)
      @storage_cost = cost
      super(company: company, **kwargs)
    end

    def action_type = "storage_usage"
    def description = "Storage usage"
    def cost = @storage_cost
  end
end
