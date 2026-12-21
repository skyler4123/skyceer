# frozen_string_literal: true

# ResourceUsageChargeable — charges Resource Usage when a priced record is
# created (docs/CREDIT_DEDUCTION.md).
#
# One line per priced model:
#   include ResourceUsageChargeable
# The charge itself is a single credit_cache INCRBY via
# CompanyCreditDeduction::ResourceUsageService — after_commit (never
# after_create, so a rolled-back transaction cannot phantom-charge), no
# balance check, no workflow_status check: suspended companies' background
# creations charge too. Unpriced resource types are a no-op in the service.
# Bulk paths (imports) suppress this callback via .without_charging and
# charge once for the whole run.
module ResourceUsageChargeable
  extend ActiveSupport::Concern

  included do
    after_commit :charge_resource_usage, on: :create
  end

  class_methods do
    # ResourceUsageChargeable is included per model; the resource type is the
    # underscored model name (Employee → :employee), matching
    # RESOURCE_USAGE_RATES keys.
    def resource_usage_type
      name.demodulize.underscore.to_sym
    end
  end

  private

  def charge_resource_usage
    return if CompanyCreditDeduction::ResourceUsageService.charging_suppressed?

    CompanyCreditDeduction::ResourceUsageService.charge(
      company: company, resource_type: self.class.resource_usage_type, source: self
    )
  end
end
