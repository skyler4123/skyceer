# frozen_string_literal: true

FactoryBot.define do
  factory :company_subscription do
    company { create(:company, country: :us) }
    plan_code { :monthly }
    duration_days { 30 }
    base_money_amount_cents { 500 }
    money_amount_cents { 500 }
    base_credit_amount { 500_000 }
    discount_basis_points { 2_000 }
    credit_amount { 600_000 }
    currency { company.currency }
    country { company.country }
    starts_at { 1.day.from_now }
    expiration_date { starts_at + duration_days.days }
    status { :pending }

    company_order do
      create(
        :company_order,
        :subscription,
        company: company,
        plan_code: :monthly,
        duration_days: 30,
        discount_basis_points: 2_000,
        base_money_amount_cents: 500,
        money_amount_cents: 500,
        base_credit_amount: 500_000,
        credit_amount: 600_000,
        currency: :usd
      )
    end

    trait :active do
      status { :active }
      starts_at { 1.day.ago }
      expiration_date { starts_at + duration_days.days }
      activated_at { 1.day.ago }
    end

    trait :scheduled do
      status { :scheduled }
      starts_at { 29.days.from_now }
      expiration_date { starts_at + duration_days.days }
    end

    trait :expired do
      status { :expired }
      starts_at { 31.days.ago }
      expiration_date { 1.day.ago }
      activated_at { 31.days.ago }
      expired_at { 1.day.ago }
    end

    trait :vn do
      company { create(:company, country: :vn, currency: :vnd) }
      base_money_amount_cents { 10_000_000 }
      money_amount_cents { 10_000_000 }
      base_credit_amount { 400_000 }
      credit_amount { 480_000 }
      currency { :vnd }
      country { :vn }

      company_order do
        create(
          :company_order,
          :subscription_vn,
          company: company,
          plan_code: :monthly,
          duration_days: 30,
          discount_basis_points: 2_000,
          base_money_amount_cents: 10_000_000,
          money_amount_cents: 10_000_000,
          base_credit_amount: 400_000,
          credit_amount: 480_000,
          currency: :vnd
        )
      end
    end
  end
end
