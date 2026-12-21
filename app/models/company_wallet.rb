# frozen_string_literal: true

# CompanyWallet — Atomic purpose: store the credit balance NUMBERS only.
#
# Why it exists: one lockable row serializes every balance mutation under
# with_lock (row-level FOR UPDATE) without manual version bookkeeping. Balances
# may go negative when a deduction exceeds the available credit; there is no
# separate debt balance.
# How it works: credit IN flows through the chain
# (CompanyTransaction → CompanyInvoice → CompanyOrder → CompanyWallet) and promo
# grants. Credit OUT has two paths (see docs/CREDIT_DEDUCTION.md): Storage
# Usage deducts live once a day (CounterUsageJob → Storage::CounterService,
# the job exception), and Resource Usage charges accumulate in credit_cache
# on resource creation, then settle into the wallet every 5 minutes via
# CompanyResourceUsageSettlementJob (CompanyCreditDeduction::ResourceSettlementService).
# No other job, import, or seed may call deduct_from! or CompanyCreditDeduction::*.
# Balances: main — real purchased credits (top-ups land here via add_credits!);
# promo — promotional credits (deducted after plan credits); subscription —
# expiring plan credits (deducted FIRST by CompanyCreditDeduction::*).
# Main associations: belongs_to :company, :walletable (polymorphic, required);
# has_many :company_wallet_logs, :company_usage_logs (dependent: :destroy).
class CompanyWallet < ApplicationRecord
  USAGE_LOGGING_WINDOW = 5.minutes

  # Single-file constant: map balance key → column name.
  BALANCES = {
    main: "main_credit_balance",
    promo: "promo_credit_balance",
    subscription: "subscription_credit_balance"
  }.freeze

  # Resource Usage pending counter method per priced type (see declarations below).
  RESOURCE_PENDING_COUNTERS = RESOURCE_USAGE_RATES.keys.to_h { |type| [ type, :"resource_pending_#{type}" ] }.freeze

  attribute :permission_resource_name, :string, default: -> { self.name }

  enum :lifecycle_status, LIFECYCLE_STATUS, prefix: true, default: :active
  enum :workflow_status, WORKFLOW_STATUS, prefix: true, default: :confirmed

  # Resource Usage pending counters (credit_cache — hot path, no DB writes per
  # create). One Kredis counter per priced resource type in
  # RESOURCE_USAGE_RATES; charges INCRBY the rate, the settlement job claims by
  # decrement-first. Access goes through the domain wrappers below only —
  # never the kredis proxies directly (docs/KREDIS.md).
  RESOURCE_USAGE_RATES.each_key do |resource_type|
    kredis_counter :"resource_pending_#{resource_type}",
      key: ->(w) { CacheKeyService.company_resource_pending(w.company_id, resource_type: resource_type) }
  end
  # Global set of company ids with pending Resource Usage, so the settlement
  # job iterates only indebted companies. The key is global (record ignored).
  kredis_set :pending_resource_companies, key: ->(_w) { CacheKeyService.credit_pending_companies }

  belongs_to :company
  belongs_to :walletable, polymorphic: true
  has_many :company_wallet_logs, dependent: :destroy
  has_many :company_usage_logs, dependent: :destroy

  # Top-up entry point (used by the credit-purchase chain via CompanyOrder#complete!).
  # Always lands on the MAIN balance — promotional credits are granted separately.

  def add_credits!(amount:, source: nil, description: nil, action_type: "top_up")
    add_to!(balance: :main, amount: amount, source: source, description: description, action_type: action_type)
  end

  # Low-level atomic mutation entry points.
  # add_to! / add_credits! are allowed from controllers, background jobs (promo
  # grants, top-up completion), and seeds. deduct is allowed ONLY via
  # CompanyCreditDeduction::* on its two paths: Storage Usage live daily
  # (CounterUsageJob → Storage::CounterService → StorageUsageService) and
  # Resource Usage settlement (CompanyResourceUsageSettlementJob →
  # ResourceSettlementService). No other job/import/seed may deduct.

  def add_to!(balance:, amount:, source: nil, description: nil, action_type: "top_up")
    column = balance_column!(balance)
    raise ArgumentError, "amount must be a positive integer" unless amount.is_a?(Integer) && amount.positive?

    with_lock do
      before = public_send(column)
      update_columns(column => public_send(column) + amount)
      CompanyWalletLog.create!(
        company: company, company_wallet: self, change_type: :credit,
        change_amount: amount, balance_before: before, balance_after: public_send(column),
        balance_type: balance, source: source, description: description
      )
      record_usage_log!(action_type: action_type, source: source, change_amount: amount, description: description)
      company.sync_credit_status!(total_credit_balance: total_credit_balance)
    end
    public_send(column)
  end

  def deduct_from!(balance:, amount:, source: nil, description: nil, action_type: "deduction", metadata: nil)
    column = balance_column!(balance)
    raise ArgumentError, "amount must be a positive integer" unless amount.is_a?(Integer) && amount.positive?

    with_lock do
      current = public_send(column)
      if balance.to_sym == :subscription && amount > [ current, 0 ].max
        raise ArgumentError, "subscription balance cannot go negative"
      end

      update_columns(column => current - amount)
      CompanyWalletLog.create!(
        company: company, company_wallet: self, change_type: :debit,
        change_amount: -amount, balance_before: current, balance_after: public_send(column),
        balance_type: balance, source: source, description: description, metadata: metadata || {}
      )
      record_usage_log!(action_type: action_type, source: source, change_amount: -amount, description: description)
      company.sync_credit_status!(total_credit_balance: total_credit_balance)
    end
    public_send(column)
  end

  # Takes up to `amount` from one balance and returns the taken amount. The
  # available balance is re-read inside the row lock, so concurrent deductions
  # serialize and cannot drive a bucket negative. Used for plan and promo
  # credits; main keeps deduct_from! so it can absorb the remainder.
  def deduct_up_to!(balance:, amount:, source: nil, description: nil, action_type: "deduction", metadata: nil)
    column = balance_column!(balance)
    raise ArgumentError, "amount must be a positive integer" unless amount.is_a?(Integer) && amount.positive?

    taken = 0
    with_lock do
      current = public_send(column)
      taken = [ amount, [ current, 0 ].max ].min

      if taken.positive?
        update_columns(column => current - taken)
        CompanyWalletLog.create!(
          company: company, company_wallet: self, change_type: :debit,
          change_amount: -taken, balance_before: current, balance_after: current - taken,
          balance_type: balance, source: source, description: description, metadata: metadata || {}
        )
        record_usage_log!(action_type: action_type, source: source, change_amount: -taken, description: description)
        company.sync_credit_status!(total_credit_balance: total_credit_balance)
      end
    end
    taken
  end

  # -- Resource Usage pending charges (credit_cache) ---------------------------

  # Adds a Resource Usage charge to this company's pending counter and marks
  # the company as owing a settlement. One Redis INCRBY — the hot path. The
  # caller (ResourceUsageService) owns pricing and failure handling.
  def charge_resource_usage!(resource_type, amount:)
    raise ArgumentError, "amount must be a positive integer" unless amount.is_a?(Integer) && amount.positive?

    resource_pending_counter!(resource_type).increment(by: amount)
    self.class.add_pending_resource_company(company_id)
  end

  def pending_resource_credits(resource_type)
    resource_pending_counter!(resource_type).value.to_i
  end

  # Total unsettled Resource Usage credits across every priced type.
  def pending_resource_total
    RESOURCE_PENDING_COUNTERS.keys.sum { |type| pending_resource_credits(type) }
  end

  # Per-type unsettled amounts with creation counts (credits are always
  # multiples of the rate, so count = credits / rate).
  def pending_resource_breakdown
    RESOURCE_USAGE_RATES.filter_map do |type, price|
      credits = pending_resource_credits(type)
      next unless credits.positive?

      { resource_type: type, credits: credits, count: credits / price }
    end
  end

  # Decrement-first claim used by the settlement job: reads the counter and
  # immediately decrements by the read amount, returning the claimed credits.
  # Safe only under the single-runner settlement lock — a concurrent claimer
  # could over-claim. Charges landing after the read stay pending.
  def claim_resource_usage!(resource_type)
    counter = resource_pending_counter!(resource_type)
    claimed = counter.value.to_i
    counter.decrement(by: claimed) if claimed.positive?
    claimed
  end

  # Returns previously claimed (but un-deducted) credits to the pending
  # counter after a failed settlement, and re-marks the company as pending.
  def release_resource_usage!(resource_type, amount)
    return unless amount.is_a?(Integer) && amount.positive?

    resource_pending_counter!(resource_type).increment(by: amount)
    self.class.add_pending_resource_company(company_id)
  end

  # Keeps the global pending set accurate after a settlement attempt.
  # Remove-then-recheck closes the race with a charge landing mid-refresh:
  # a charge that increments after the zero read always re-adds itself.
  def refresh_resource_pending_membership
    if pending_resource_total.zero?
      self.class.remove_pending_resource_company(company_id)
      self.class.add_pending_resource_company(company_id) if pending_resource_total.positive?
    else
      self.class.add_pending_resource_company(company_id)
    end
  end

  # Company ids with unsettled Resource Usage (settlement job entry point).
  def self.pending_resource_company_ids
    new.pending_resource_companies.members.map(&:to_s)
  end

  def self.add_pending_resource_company(company_id)
    new.pending_resource_companies.add(company_id.to_s)
  end

  def self.remove_pending_resource_company(company_id)
    new.pending_resource_companies.remove(company_id.to_s)
  end

  # Single-runner lock for the settlement job. Yields when acquired and
  # returns true; returns false (without yielding) when another run holds it.
  def self.with_resource_settlement_lock
    key = CacheKeyService.credit_resource_settlement_lock
    token = SecureRandom.uuid
    acquired = Rails.credit_cache.write(
      key, token, expires_in: RESOURCE_USAGE_SETTLEMENT_LOCK_TTL_SECONDS, unless_exist: true
    )
    return false unless acquired

    begin
      yield
    ensure
      Rails.credit_cache.delete(key) if Rails.credit_cache.read(key) == token
    end
    true
  end

  # Forfeits the active plan's remaining credits when its term ends and there is
  # no next plan to activate. Only CompanySubscriptions::AutoBalanceService may
  # call this (a lifecycle write-off, not usage).
  def expire_subscription_credits!(source: nil, description: nil)
    expired = 0
    with_lock do
      current = subscription_credit_balance
      raise ArgumentError, "subscription balance cannot be negative" if current.negative?

      if current.positive?
        expired = current
        update_columns(subscription_credit_balance: 0)
        CompanyWalletLog.create!(
          company: company, company_wallet: self, change_type: :adjustment,
          change_amount: -expired, balance_before: expired, balance_after: 0,
          balance_type: :subscription, source: source,
          description: description || "Subscription plan ended — unused plan credits forfeited"
        )
        company.sync_credit_status!(total_credit_balance: total_credit_balance)
      end
    end
    expired
  end

  # Replaces the plan bucket with the next plan's full grant in one transaction:
  # the old remainder is forfeited (adjustment log) and the new grant is added
  # (credit log). Only the subscription services may call this.
  def auto_balance_subscription!(next_amount:, expired_source:, activated_source:, description: nil)
    unless next_amount.is_a?(Integer) && next_amount.positive?
      raise ArgumentError, "next_amount must be a positive integer"
    end

    forfeited = 0
    with_lock do
      current = subscription_credit_balance
      raise ArgumentError, "subscription balance cannot be negative" if current.negative?

      if current.positive?
        forfeited = current
        update_columns(subscription_credit_balance: 0)
        CompanyWalletLog.create!(
          company: company, company_wallet: self, change_type: :adjustment,
          change_amount: -forfeited, balance_before: forfeited, balance_after: 0,
          balance_type: :subscription, source: expired_source,
          description: "Previous plan ended — unused plan credits forfeited"
        )
      end

      update_columns(subscription_credit_balance: next_amount)
      CompanyWalletLog.create!(
        company: company, company_wallet: self, change_type: :credit,
        change_amount: next_amount, balance_before: 0, balance_after: next_amount,
        balance_type: :subscription, source: activated_source,
        description: description || "Next plan activated"
      )
      record_usage_log!(
        action_type: "subscription_activation", source: activated_source,
        change_amount: next_amount, description: description || "Next plan activated"
      )
      company.sync_credit_status!(total_credit_balance: total_credit_balance)
    end
    forfeited
  end

  def usage_logging_active?
    usage_logging_until.present? && usage_logging_until > Time.current
  end

  # Usable balance = plan + promo + purchased credits. May be negative when a
  # deduction exceeded the available credit.
  def total_credit_balance
    main_credit_balance + promo_credit_balance + subscription_credit_balance
  end

  def enable_usage_logging!(window: USAGE_LOGGING_WINDOW)
    update!(usage_logging_until: Time.current + window)
  end

  def disable_usage_logging!
    update!(usage_logging_until: nil)
  end

  private

  def resource_pending_counter!(resource_type)
    method_name = RESOURCE_PENDING_COUNTERS[resource_type.to_sym]
    raise ArgumentError, "unknown resource type: #{resource_type}" unless method_name

    public_send(method_name)
  end

  def balance_column!(balance)
    column = BALANCES[balance.to_sym]
    raise ArgumentError, "unknown balance: #{balance}" unless column

    column
  end

  def record_usage_log!(action_type:, source:, change_amount:, description:)
    return unless usage_logging_active?

    CompanyUsageLog.create!(
      company: company, company_wallet: self,
      action_type: action_type, change_amount: change_amount,
      balance_after: total_credit_balance, source: source, description: description
    )
  end
end
