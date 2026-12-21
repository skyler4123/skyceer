# frozen_string_literal: true

# CompanyCreditDeduction::ResourceSettlementService — drains one company's
# credit_cache pending Resource Usage into its wallet (docs/CREDIT_DEDUCTION.md).
#
# Claim protocol (never double-charge): decrement-first per type, then ONE
# aggregated deduction (plan → promo → main, main may go negative) via
# BaseService.deduct_amount. If the deduction raises, every claimed amount is
# released back to pending and the next run retries. Settled totals are
# written straight to CompanyDailyUsage/CompanyMonthlyUsage — the credit_usage
# counter is NOT used on this path (it remains the Storage Usage drain).
# Suspended companies settle like any other: charges accrued while suspended
# (jobs/imports creating resources) land here and push main further negative.
module CompanyCreditDeduction
  class ResourceSettlementService
    def self.call(company:)
      new(company: company).call
    end

    def initialize(company:)
      @company = company
    end

    # Returns true when a positive pending total was settled.
    def call
      wallet = @company.company_wallet
      return false unless wallet

      claimed = claim_all(wallet)
      total = claimed.values.sum
      return false if total.zero?

      metadata = settlement_metadata(claimed, total)

      begin
        CompanyCreditDeduction::BaseService.deduct_amount(
          company: @company, amount: total,
          description: settlement_description(claimed),
          action_type: "resource_usage",
          metadata: metadata
        )
      rescue StandardError => e
        claimed.each { |type, credits| wallet.release_resource_usage!(type, credits) }
        Rails.logger.error("[ResourceSettlement] company=#{@company.id}: #{e.message}")
        return false
      end

      record_settled_usage(total)
      record_resource_log(wallet, total, metadata)
      wallet.refresh_resource_pending_membership
      true
    end

    private

    def claim_all(wallet)
      RESOURCE_USAGE_RATES.each_key.filter_map do |type|
        claimed = wallet.claim_resource_usage!(type)
        [ type, claimed ] if claimed.positive?
      end.to_h
    end

    # "[ResourceUsage] company=42 credits=2700 breakdown=..." — the wallet log
    # description carries the same human-readable settlement line.
    def settlement_description(claimed)
      parts = claimed.map do |type, credits|
        count = credits / RESOURCE_USAGE_RATES.fetch(type)
        "#{type.to_s.humanize} ×#{count} (#{number(credits)} credits)"
      end
      "Resource usage settlement — #{parts.join(', ')}"
    end

    def settlement_metadata(claimed, total)
      breakdown = claimed.to_h do |type, credits|
        [ type.to_s, { "credits" => credits, "count" => credits / RESOURCE_USAGE_RATES.fetch(type) } ]
      end
      { "breakdown" => breakdown, "total_credits" => total }
    end

    # Always-on Resource Logs (Usage page): ONE row per settlement scan,
    # written at settlement time — never on the creation hot path. The
    # per-type detail lives in metadata["breakdown"] (same shape as the
    # wallet-log metadata), so change/balance_after describe the single
    # aggregated deduction truthfully.
    def record_resource_log(wallet, total, metadata)
      CompanyUsageLog.create!(
        company: @company, company_wallet: wallet,
        action_type: "resource_usage", source: nil,
        change_amount: -total, balance_after: wallet.reload.total_credit_balance,
        description: "Resource usage settlement", metadata: metadata
      )
    end

    def record_settled_usage(total)
      now = Time.current
      date = now.to_date

      CompanyDailyUsage.find_or_create_for(@company, date).add_hour_usage(now.hour, total)
      CompanyMonthlyUsage.find_or_create_for(@company, date.beginning_of_month).add_day_usage(date.day, total)
    end

    def number(value)
      ActiveSupport::NumberHelper.number_to_delimited(value)
    end
  end
end
