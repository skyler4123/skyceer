# frozen_string_literal: true

# CompanyCreditDeduction::StorageUsageService — deducts one storage scan's
# credits at an explicit cost computed by Storage::CounterService.
#
# Unlike the controller-action subclasses, the cost is not a flat
# CREDIT_USAGE_RATES entry: it is the floored per-GB amount for the bytes
# above the free tier in that scan. The deduction core (plan → promo → main,
# negative-main allowed) and usage metering are inherited from BaseService
# unchanged.
#
# BOUNDARY EXCEPTION (docs/CREDIT_DEDUCTION.md): this service's only caller
# is Storage::CounterService, driven by CounterUsageJob — the single
# background job allowed to deduct credits, because stored bytes are passive
# state the company owns, not an action the system performed.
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
