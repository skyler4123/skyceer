# frozen_string_literal: true

FactoryBot.define do
  factory :system_referral do
    user { create(:user, :company_owner) }

    trait :with_pool do
      available_credits { 1_000 }
      earned_credits { 1_000 }
    end
  end

  factory :system_referral_appointment do
    system_referral
    referrer_user { system_referral.user }
    referred_user { create(:user, :company_owner) }
    referrer_credits { SYSTEM_REFERRAL_REFERRER_CREDITS }
    referred_credits { SYSTEM_REFERRAL_REFERRED_CREDITS }
  end

  factory :system_referral_allocation do
    credits { 100 }
    system_referral
    company { create(:company, user: system_referral.user) }
  end
end
