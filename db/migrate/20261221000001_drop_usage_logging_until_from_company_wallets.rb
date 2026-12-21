# frozen_string_literal: true

# Resource Logs are always-on settlement rows now (docs/CREDIT_DEDUCTION.md):
# the opt-in 5-minute usage-logging window and its wallet column are gone.
class DropUsageLoggingUntilFromCompanyWallets < ActiveRecord::Migration[8.0]
  def change
    remove_column :company_wallets, :usage_logging_until, :datetime
  end
end
