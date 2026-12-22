# frozen_string_literal: true

# SystemReferrals::AllocateService — moves pool credits into one of the
# owner's own company wallets (promo balance). One transaction under the
# referral row lock: check balance -> create allocation ledger row ->
# debit pool -> credit wallet (writes the CompanyWalletLog audit row with
# source = allocation). Money-IN only; no reversal/clawback in v1.
#
# Returns { success: true, allocation: } | { success: false, errors: [...] }.
module SystemReferrals
  class AllocateService
    def self.call(user:, company:, amount:)
      new(user: user, company: company, amount: amount).call
    end

    def initialize(user:, company:, amount:)
      @user = user
      @company = company
      @amount = amount.is_a?(String) ? amount.strip.to_i : amount
    end

    def call
      return failure("Choose a company to add credits to.") if @company.blank?
      return failure("This company does not belong to you.") unless @company.user_id == @user.id
      return failure("Enter an amount greater than zero.") unless @amount.is_a?(Integer) && @amount.positive?

      allocation = nil
      SystemReferral.transaction do
        referral = SystemReferral.lock.find_by(user: @user)
        return failure("You have no referral credits to allocate yet.") if referral.nil?
        return failure("Amount exceeds your available referral credits.") if @amount > referral.available_credits

        wallet = @company.company_wallet
        return failure("This company has no wallet yet.") if wallet.nil?

        allocation = SystemReferralAllocation.create!(
          system_referral: referral, company: @company, credits: @amount
        )
        referral.debit_pool!(@amount)
        wallet.add_to!(
          balance: :promo, amount: @amount, source: allocation,
          description: "System referral credits allocated",
          action_type: "system_referral_allocation"
        )
      end
      { success: true, allocation: allocation }
    rescue ActiveRecord::RecordInvalid => e
      failure(*e.record.errors.full_messages)
    end

    private
      def failure(*errors)
        { success: false, errors: errors.flatten }
      end
  end
end
