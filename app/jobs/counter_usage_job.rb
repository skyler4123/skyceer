# frozen_string_literal: true

# Counts stored bytes per company every day and deducts credits for usage
# above the free tier (see Storage::CounterService, docs/STORAGE.md §7).
#
# This is the single background job allowed to deduct credits — the exception
# to the controller-only rule documented in docs/CREDIT_DEDUCTION.md and
# mechanically allowlisted in spec/services/credit_deduction_boundary_spec.rb.
# Stored bytes are passive state the company owns, unlike company-wide
# background processing, which stays free-credit.
#
# Free-credit conventions otherwise hold: disabled companies are skipped via
# Company.for_background_jobs, and one company's failure never stops the scan.
class CounterUsageJob < ApplicationJob
  queue_as :default

  def perform(scan_index = 0)
    scanned_at = Time.current
    usage_date = scanned_at.to_date

    Company.for_background_jobs.find_each(batch_size: 50) do |company|
      Storage::CounterService.call(
        company: company,
        usage_date: usage_date,
        scanned_at: scanned_at,
        scan_index: scan_index
      )
    rescue StandardError => e
      Rails.logger.error("[CounterUsage] company #{company.id}: #{e.message}")
    end
  end
end
