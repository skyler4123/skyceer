# frozen_string_literal: true

# Drains credit_cache Resource Usage pending counters into company wallets
# every RESOURCE_USAGE_SETTLEMENT_INTERVAL_SECONDS (recurring.yml mirrors the
# constant: every 5 minutes). Iterates only the pending-companies set — never
# a key scan and never Company.for_background_jobs: suspended companies MUST
# settle (their background creations keep accruing charges, main goes
# negative), and a disabled company with leftover pending settles too.
#
# Single-runner: the whole sweep runs under CompanyWallet's credit_cache
# lock, so overlapping runs cannot claim the same amounts twice. Per-company
# failures are rescued and logged; the company's claim is released back to
# pending by ResourceSettlementService for the next run.
class CompanyResourceUsageSettlementJob < ApplicationJob
  queue_as :default

  def perform
    locked = CompanyWallet.with_resource_settlement_lock { settle_all }
    Rails.logger.info("[ResourceSettlement] skipped — another run holds the lock") unless locked
  end

  private

  def settle_all
    CompanyWallet.pending_resource_company_ids.each_slice(RESOURCE_USAGE_SETTLEMENT_BATCH_SIZE) do |batch|
      batch.each { |company_id| settle_company(company_id) }
    end
  end

  def settle_company(company_id)
    company = Company.find_by(id: company_id)
    unless company&.company_wallet
      CompanyWallet.remove_pending_resource_company(company_id)
      return
    end

    CompanyCreditDeduction::ResourceSettlementService.call(company: company)
  rescue StandardError => e
    Rails.logger.error("[ResourceSettlement] company #{company_id}: #{e.message}")
  end
end
