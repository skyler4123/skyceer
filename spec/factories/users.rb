# spec/factories/users.rb
FactoryBot.define do
  factory :user do
    initialize_with do
      Seed::UserService.new(system_role: :company_employee)
    end

    trait :company_owner do
      initialize_with do
        Seed::UserService.new(system_role: :company_owner)
      end
    end

    trait :admin do
      initialize_with do
        Seed::UserService.new(system_role: :admin, email: SKYCEER_ADMIN_EMAILS.first)
      end
    end

    trait :super_admin do
      initialize_with do
        Seed::UserService.new(system_role: :super_admin, email: SKYCEER_SUPER_ADMIN_EMAILS.first)
      end
    end
  end
end
