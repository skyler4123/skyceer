# frozen_string_literal: true

# app/services/storage/counter_service.rb
#
# Counts one company's stored bytes for one scan slot, writes the audit log
# (CompanyStorageUsageLog), and deducts credits for the bytes above the free
# tier. Called by CounterUsageJob (daily) — see docs/STORAGE.md §7 and the
# deduction-boundary exception in docs/CREDIT_DEDUCTION.md.
#
# Formula (exact byte math, floored per scan):
#   due = excess_bytes * STORAGE_CREDITS_PER_GB_PER_DAY
#         / (1.gigabyte * STORAGE_SCANS_PER_DAY)
# e.g. 510 MB stored → 260 MB over → (260 × 100) / 1024 = 25 credits.
#
# Idempotency: a scan slot that already has a log row returns that row and
# never charges twice. Deduction is skipped (log still records credits_due)
# for suspended companies (no debt spiral while they cannot reach Storage to
# delete files), system companies, and companies without a wallet.
module Storage
  class CounterService
    def self.call(company:, usage_date:, scanned_at:, scan_index: 0)
      new(company: company, usage_date: usage_date, scanned_at: scanned_at, scan_index: scan_index).call
    end

    # Shared billing math — the scan above and the dev seed
    # (Seed::StorageUsageService) must never drift apart.
    def self.excess_bytes(total_bytes, free_tier_bytes: STORAGE_FREE_TIER_BYTES)
      [ total_bytes.to_i - free_tier_bytes, 0 ].max
    end

    def self.credits_due(
      total_bytes,
      free_tier_bytes: STORAGE_FREE_TIER_BYTES,
      credits_per_gb_per_day: STORAGE_CREDITS_PER_GB_PER_DAY,
      scans_per_day: STORAGE_SCANS_PER_DAY
    )
      excess_bytes(total_bytes, free_tier_bytes: free_tier_bytes) *
        credits_per_gb_per_day / (1.gigabyte.to_i * scans_per_day)
    end

    def initialize(company:, usage_date:, scanned_at:, scan_index: 0)
      @company = company
      @usage_date = usage_date
      @scanned_at = scanned_at
      @scan_index = scan_index
    end

    def call
      existing = CompanyStorageUsageLog.find_by(company: @company, usage_date: @usage_date, scan_index: @scan_index)
      return existing if existing

      log = build_log
      CompanyStorageUsageLog.transaction do
        log.save!
        charge(log)
      end
      log
    rescue ActiveRecord::RecordNotUnique
      CompanyStorageUsageLog.find_by!(company: @company, usage_date: @usage_date, scan_index: @scan_index)
    end

    private

    def build_log
      CompanyStorageUsageLog.new(
        company: @company,
        usage_date: @usage_date,
        scan_index: @scan_index,
        scanned_at: @scanned_at,
        total_bytes: total_bytes,
        free_tier_bytes: STORAGE_FREE_TIER_BYTES,
        excess_bytes: excess_bytes,
        credits_per_gb_per_day: STORAGE_CREDITS_PER_GB_PER_DAY,
        scans_per_day: STORAGE_SCANS_PER_DAY,
        credits_due: credits_due,
        credits_charged: 0
      )
    end

    def total_bytes
      @total_bytes ||= @company.stored_files.sum(:file_size).to_i
    end

    def excess_bytes
      @excess_bytes ||= self.class.excess_bytes(total_bytes)
    end

    def credits_due
      self.class.credits_due(total_bytes)
    end

    def charge(log)
      return if log.credits_due.zero?

      reason = skip_reason
      if reason
        log.update!(skip_reason: reason)
        return
      end

      deducted = CompanyCreditDeduction::StorageUsageService.call(company: @company, cost: log.credits_due)
      log.update!(credits_charged: deducted ? log.credits_due : 0, skip_reason: deducted ? nil : "no_wallet")
    end

    def skip_reason
      return "company_suspended" if @company.workflow_status_suspend?
      return "system_company" if @company.system_company?
      return "no_wallet" if @company.company_wallet.nil?

      nil
    end
  end
end
