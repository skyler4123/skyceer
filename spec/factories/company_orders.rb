# frozen_string_literal: true

FactoryBot.define do
  factory :company_order do
    company { create(:company, country: :us) }
    user { company.user }
    money_amount_cents { 500 }
    credit_amount { 500_000 }
    currency { :usd }
    workflow_status { :pending }

    trait :subscription do
      kind { :subscription }
      plan_code { :monthly }
      duration_days { 30 }
      discount_basis_points { 2_000 }
      base_money_amount_cents { 500 }
      money_amount_cents { 500 }
      base_credit_amount { 500_000 }
      credit_amount { 600_000 }
    end

    trait :subscription_vn do
      company { create(:company, country: :vn, currency: :vnd) }
      kind { :subscription }
      plan_code { :monthly }
      duration_days { 30 }
      discount_basis_points { 2_000 }
      base_money_amount_cents { 10_000_000 }
      money_amount_cents { 10_000_000 }
      base_credit_amount { 400_000 }
      credit_amount { 480_000 }
      currency { :vnd }
    end
  end
end
