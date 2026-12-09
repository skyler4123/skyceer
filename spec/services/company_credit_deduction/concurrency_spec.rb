# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Company wallet concurrent plan deductions", type: :model do
  it "never drives the plan bucket negative" do
    company = create(:company, :without_signup_promo)
    wallet = company.company_wallet
    wallet.add_to!(balance: :subscription, amount: 10)

    results = Queue.new
    threads = 2.times.map do
      Thread.new do
        ActiveRecord::Base.connection_pool.with_connection do
          results << CompanyWallet.find(wallet.id).deduct_up_to!(balance: :subscription, amount: 10)
        end
      end
    end
    threads.each(&:join)

    taken = []
    taken << results.pop until results.empty?

    expect(taken).to contain_exactly(0, 10)
    expect(wallet.reload.subscription_credit_balance).to eq(0)
    expect(CompanyWalletLog.where(balance_type: :subscription, change_type: :debit).count).to eq(1)
  end
end
