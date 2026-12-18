# frozen_string_literal: true

FactoryBot.define do
  factory :storage_campaign do
    source_service { "test" }
    target_service { "test_backup" }
    status { :pending }

    trait :backfilling do
      status { :backfilling }
      started_at { Time.current }
    end
  end
end
