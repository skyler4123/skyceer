# frozen_string_literal: true

# SystemReferrals::CodeService — find-or-create a user's referral code/pool
# row. The code is generated once by the model callback and never changes;
# collisions retry against the unique index. Used by the referral page
# (owner viewing their code) and the grant service (referred side may not
# have visited the page yet).
module SystemReferrals
  class CodeService
    MAX_ATTEMPTS = 5

    def self.ensure_for(user)
      new(user: user).ensure_for
    end

    def initialize(user:)
      @user = user
    end

    def ensure_for
      existing = SystemReferral.find_by(user: @user)
      return existing if existing

      attempts = 0
      begin
        attempts += 1
        SystemReferral.create!(user: @user)
      rescue ActiveRecord::RecordNotUnique
        SystemReferral.find_by!(user: @user)
      rescue ActiveRecord::RecordInvalid
        retry if attempts < MAX_ATTEMPTS && SystemReferral.find_by(user: @user).blank?

        retry if attempts < MAX_ATTEMPTS

        raise
      end
    end
  end
end
