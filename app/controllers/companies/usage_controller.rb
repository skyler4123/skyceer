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
# Opt-in detail logging (docs/ATOMIC_PURPOSE.md — live credit inspection):
# POST .../usage/enable_logging opens a short recording window on the wallet
# (CompanyWallet#enable_usage_logging!), POST .../usage/disable_logging closes it.
# While active, show also returns that window's CompanyUsageLog rows.
#
# Storage history is separate and always returned (no toggle): the latest
# STORAGE_HISTORY_LIMIT CompanyStorageUsageLog rows, newest first, for the
# Usage page's Storage Logs card (docs/STORAGE.md §7).
class Companies::UsageController < Companies::ApplicationController
  # Read-only usage stays available so a suspended company can see what drained
  # its balance while recovering.
  skip_before_action :block_suspended_company

  # Single-file constant: max detail rows returned for the active window.
  USAGE_LOGS_LIMIT = 50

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
          usage_logging: usage_logging_payload(wallet),
          usage_logs: active_window_logs(wallet),
          storage_logs: storage_logs_payload(current_company)
        }
      end
    end
  end

  def enable_logging
    wallet = current_company.company_wallet
    return render_wallet_missing unless wallet

    wallet.enable_usage_logging!
    render json: {
      message: "Usage logging started — recording credit movements for #{CompanyWallet::USAGE_LOGGING_WINDOW / 60} minutes",
      usage_logging: usage_logging_payload(wallet)
    }
  end

  def disable_logging
    wallet = current_company.company_wallet
    return render_wallet_missing unless wallet

    wallet.disable_usage_logging!
    render json: {
      message: "Usage logging stopped",
      usage_logging: usage_logging_payload(wallet)
    }
  end

  private

  def usage_logging_payload(wallet)
    until_time = wallet&.usage_logging_until
    active = wallet.present? && wallet.usage_logging_active?
    {
      active: active,
      until: until_time&.iso8601,
      seconds_remaining: active ? ((until_time - Time.current).ceil).clamp(0, nil) : 0
    }
  end

  # Detail rows exist only inside the active window — once it closes (or is
  # stopped) the table falls back to an empty layout.
  def active_window_logs(wallet)
    return [] unless wallet&.usage_logging_active?

    window_start = wallet.usage_logging_until - CompanyWallet::USAGE_LOGGING_WINDOW
    wallet.company_usage_logs
      .where(created_at: window_start..)
      .order(created_at: :desc)
      .limit(USAGE_LOGS_LIMIT)
      .map { |log| format_usage_log(log) }
  end

  # Always returned, independent of the opt-in logging window above.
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
      description: log.description,
      created_at: log.created_at.iso8601
    }
  end

  def render_wallet_missing
    render json: { errors: [ "Wallet not found" ] }, status: :unprocessable_content
  end
end
