# frozen_string_literal: true

# CompanyStorageUsageLog — Atomic purpose: one company's storage scan snapshot
# for one scan slot, with the credits it caused.
#
# Why it exists: CounterUsageJob bills stored bytes daily; this row is the
# durable audit trail (bytes counted, free tier and rate in force, credits due
# vs charged) so charges can be explained and pricing tuned from real data.
# How it works: written only by Storage::CounterService. The unique
# [company, usage_date, scan_index] index makes a scan slot idempotent — a
# re-run finds the existing row instead of charging twice. credits_charged is
# 0 when the scan was skipped (metadata skip_reason: company_suspended,
# system_company, no_wallet); credits_due still records what would have been
# due. Rate/free-tier/scans values are snapshots — later constant changes
# never rewrite history.
# Main associations: belongs_to :company (required).
class CompanyStorageUsageLog < ApplicationRecord
  store_accessor :metadata, :skip_reason
  attribute :permission_resource_name, :string, default: -> { self.name }

  # --- Enums ---
  enum :lifecycle_status, LIFECYCLE_STATUS, prefix: true, default: :active
  enum :workflow_status, WORKFLOW_STATUS, prefix: true, default: :confirmed

  # --- Associations ---
  belongs_to :company

  # --- Validations ---
  validates :usage_date, presence: true
  validates :scanned_at, presence: true
  validates :scan_index, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validates :total_bytes, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validates :free_tier_bytes, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validates :excess_bytes, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validates :credits_per_gb_per_day, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validates :scans_per_day, numericality: { only_integer: true, greater_than_or_equal_to: 1 }
  validates :credits_due, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validates :credits_charged, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validates :usage_date, uniqueness: { scope: [ :company_id, :scan_index ] }
end
