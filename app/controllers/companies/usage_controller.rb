# frozen_string_literal: true

# Companies::UsageController — Usage dashboard (hot-path aware).
# Shell-first GET /companies/:id/usage: HTML shell + JSON with wallet snapshot +
# 7-day daily totals (CompanyDailyUsage) + live unsynced delta + monthly total
# (CompanyMonthlyUsage).
# today_total = DB total_credits + live_delta, where live_delta = the storage
# credit_usage counter (drained hourly by CompanyUsageSyncJob) + pending
# Resource Usage in credit_cache (drained every 5 minutes by
# CompanyResourceUsageSettlementJob) — so a record created a second ago is
# already visible. Wallet buckets are the SETTLED balances; pending charges
# are reported separately (pending_resource_credits / breakdown) and the
# effective total is DB total − pending. See docs/CREDIT_DEDUCTION.md.
#
# Resource Logs are always-on settlement rows (CompanyUsageLog, written by
# ResourceSettlementService one per run with the per-type breakdown in
# metadata; legacy per-type rows keep their empty metadata) — no toggle.
#
# Storage history is separate and always returned (no toggle): the latest
# STORAGE_HISTORY_LIMIT CompanyStorageUsageLog rows, newest first, for the
# Usage page's Storage Logs card (docs/STORAGE.md §7).
class Companies::UsageController < Companies::ApplicationController
  # Read-only usage stays available so a suspended company can see what drained
  # its balance while recovering.
  skip_before_action :block_suspended_company

  # Single-file constant: max Resource Log rows returned (newest first).
  RESOURCE_LOGS_LIMIT = 50

  def show
    respond_to do |format|
      format.html { render html: "", layout: true }
      format.json do
        wallet = current_company.company_wallet
        subscription = current_company.company_subscriptions.status_active.order(:starts_at).last
        today = Time.current.to_date
        days = (6.days.ago.to_date..today).to_a
        rows = CompanyDailyUsage.where(company: current_company, usage_date: days).index_by(&:usage_date)
        pending_total = wallet&.pending_resource_total || 0
        live_delta = current_company.credit_usage_delta + pending_total
        monthly = CompanyMonthlyUsage.find_by(company: current_company, usage_month: today.beginning_of_month)

        daily_usage = days.map do |date|
          total = rows[date]&.total_credits.to_i
          total += live_delta if date == today
          { date: date.to_s, total_credits: total }
        end

        render json: {
          wallet: {
            main_credit_balance: wallet&.main_credit_balance || 0,
            promo_credit_balance: wallet&.promo_credit_balance || 0,
            subscription_credit_balance: wallet&.subscription_credit_balance || 0,
            subscription_expires_at: subscription&.expiration_date,
            subscription_plan_code: subscription&.plan_code,
            pending_resource_credits: pending_total,
            pending_resource_breakdown: wallet&.pending_resource_breakdown || [],
            effective_total_credit_balance: (wallet&.total_credit_balance || 0) - pending_total,
            currency: current_company.currency
          },
          daily_usage: daily_usage,
          today_total: daily_usage.last[:total_credits],
          live_delta: live_delta,
          monthly_total: monthly&.total_credits.to_i + live_delta,
          resource_logs: resource_logs_payload(wallet),
          storage_logs: storage_logs_payload(current_company)
        }
      end
    end
  end

  private

  # Always-on Resource Logs: newest settlement detail rows first.
  def resource_logs_payload(wallet)
    return [] unless wallet

    wallet.company_usage_logs
      .order(created_at: :desc, id: :desc)
      .limit(RESOURCE_LOGS_LIMIT)
      .map { |log| format_usage_log(log) }
  end

  def storage_logs_payload(company)
    company.company_storage_usage_logs
      .order(usage_date: :desc, scan_index: :desc)
      .limit(STORAGE_HISTORY_LIMIT)
      .map { |log| format_storage_log(log) }
  end

  def format_storage_log(log)
    {
      id: log.id,
      scanned_at: log.scanned_at.iso8601,
      total_bytes: log.total_bytes,
      excess_bytes: log.excess_bytes,
      credits_due: log.credits_due,
      credits_charged: log.credits_charged,
      skip_reason: log.skip_reason
    }
  end

  def format_usage_log(log)
    {
      id: log.id,
      action_type: log.action_type,
      change_amount: log.change_amount,
      balance_after: log.balance_after,
      metadata: log.metadata || {},
      description: log.description,
      created_at: log.created_at.iso8601
    }
  end
end
