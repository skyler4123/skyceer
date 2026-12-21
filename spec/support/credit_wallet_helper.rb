# frozen_string_literal: true

# Reusable wallet seeder for credit-deduction tests.
# See docs/CREDIT_DEDUCTION.md §7 — all deduction tests must seed via this helper.
module RandomizedWalletHelper
  # Clears the signup promo baseline, then seeds promo + main with random
  # integers with headroom for a few resource-rate settlement deducts. Pass
  # subscription_range to also seed the plan bucket (the caller must create an
  # active CompanySubscription separately). Returns a snapshot for relative
  # assertions.
  #
  # Why dual-both: validates plan/promo priority
  # (CompanyCreditDeduction::BaseService drains subscription → promo → main)
  # and ensures the buckets are exercised in one run.
  def seed_random_wallet!(company, promo_range: 200..500, main_range: 200..500, subscription_range: nil)
    promo_start = rand(promo_range)
    main_start = rand(main_range)
    subscription_start = subscription_range ? rand(subscription_range) : 0

    wallet = company.company_wallet
    wallet.update_columns(
      main_credit_balance: 0,
      promo_credit_balance: 0,
      subscription_credit_balance: 0
    )
    wallet.add_to!(balance: :promo, amount: promo_start)
    wallet.add_to!(balance: :main, amount: main_start)
    wallet.add_to!(balance: :subscription, amount: subscription_start) if subscription_start.positive?

    { promo_start: promo_start, main_start: main_start, subscription_start: subscription_start }
  end
end

RSpec.configure do |config|
  config.include RandomizedWalletHelper
end
