# frozen_string_literal: true

# CompanyUsageLog — Atomic purpose: always-on Resource Logs detail rows, one
# per resource type per settlement, explaining WHY a wallet balance moved
# (action_type mirrors RESOURCE_USAGE_RATES keys).
#
# Why it exists: settlement aggregates pending charges into wallet-log rows;
# these rows keep the per-type breakdown queryable for the Usage page's
# Resource Logs card without string-matching wallet-log descriptions.
# How it works: written ONLY by CompanyCreditDeduction::ResourceSettlementService
# after a successful aggregated deduction — never on the creation hot path.
# Main associations: belongs_to :company, :company_wallet (required);
# belongs_to :source, polymorphic: true (optional).
class CompanyUsageLog < ApplicationRecord
  # Resource types only (RESOURCE_USAGE_RATES keys, e.g. "employee").
  VALID_ACTION_TYPES = RESOURCE_USAGE_RATES.keys.map(&:to_s).freeze

  attribute :permission_resource_name, :string, default: -> { self.name }

  enum :lifecycle_status, LIFECYCLE_STATUS, prefix: true, default: :active
  enum :workflow_status, WORKFLOW_STATUS, prefix: true, default: :confirmed
  belongs_to :company
  belongs_to :company_wallet
  belongs_to :source, polymorphic: true, optional: true

  validates :action_type, presence: true, inclusion: { in: VALID_ACTION_TYPES }
  validates :change_amount, :balance_after, presence: true, numericality: { only_integer: true }
end
