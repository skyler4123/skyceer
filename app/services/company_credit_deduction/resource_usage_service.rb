# frozen_string_literal: true

# CompanyCreditDeduction::ResourceUsageService — charges Resource Usage when a
# priced resource record is created (docs/CREDIT_DEDUCTION.md).
#
# The hot path is deliberately tiny: one Redis INCRBY on the company's pending
# counter in credit_cache (CompanyWallet#charge_resource_usage!). No DB
# writes, no wallet lock, no balance check — creation always succeeds, even
# for suspended companies. CompanyResourceUsageSettlementJob drains the
# counters into the wallet every 5 minutes.
#
# Triggers: ResourceUsageChargeable's after_commit on priced models, and
# Imports::RunService bulk charges at run end (per-row callbacks suppressed
# via .without_charging). Failure policy: rescue, log, return false — the
# charge is lost (friendly: never double-charge, see plan).
module CompanyCreditDeduction
  class ResourceUsageService
    CHARGEABLE_TYPES = RESOURCE_USAGE_RATES.keys.freeze
    SUPPRESSED_KEY = :credit_resource_charging_suppressed

    def self.charge(company:, resource_type:, source: nil)
      new(company: company, resource_type: resource_type, source: source, count: 1).call
    end

    # One aggregated charge for `count` creations (imports). amount = rate × count.
    def self.charge_bulk(company:, resource_type:, count:)
      new(company: company, resource_type: resource_type, source: nil, count: count.to_i).call
    end

    # Suppresses per-record charges inside the block (bulk paths charge once).
    def self.without_charging
      previous = Thread.current[SUPPRESSED_KEY]
      Thread.current[SUPPRESSED_KEY] = true
      yield
    ensure
      Thread.current[SUPPRESSED_KEY] = previous
    end

    def self.charging_suppressed?
      Thread.current[SUPPRESSED_KEY] == true
    end

    def initialize(company:, resource_type:, source: nil, count: 1)
      @company = company
      @resource_type = resource_type.to_sym
      @source = source
      @count = count
    end

    def call
      price = RESOURCE_USAGE_RATES[@resource_type]
      return false unless price && @count.positive?

      wallet = @company&.company_wallet
      return false unless wallet

      amount = price * @count
      wallet.charge_resource_usage!(@resource_type, amount: amount)
      record_usage_log!(wallet, amount)
      true
    rescue StandardError => e
      # A lost charge is acceptable (friendly policy); a raised error or a
      # double charge is not. Creation already committed — never re-raise.
      Rails.logger.warn(
        "[ResourceUsage] charge failed company=#{@company&.id} " \
        "resource_type=#{@resource_type}: #{e.class}: #{e.message}"
      )
      false
    end

    private

    # Opt-in detail logging (5-minute window): one row per charge carrying the
    # created record as source, balance_after = effective (settled − pending).
    # Reloads the wallet first: long-lived company objects (jobs, imports)
    # may hold an association loaded before the window was enabled.
    def record_usage_log!(wallet, amount)
      wallet.reload
      return unless wallet.usage_logging_active?

      CompanyUsageLog.create!(
        company: @company, company_wallet: wallet,
        action_type: @resource_type.to_s, source: @source,
        change_amount: -amount,
        balance_after: wallet.total_credit_balance - wallet.pending_resource_total,
        description: charge_description(amount)
      )
    end

    def charge_description(amount)
      label = @resource_type.to_s.humanize
      @count > 1 ? "#{label} ×#{@count} created" : "#{label} created"
    end
  end
end
