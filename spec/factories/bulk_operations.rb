# frozen_string_literal: true

FactoryBot.define do
  factory :bulk_operation do
    user
    namespace
    uuid { SecureRandom.uuid }
    operation_type { 'create' }
    target_resource { 'notes' }
    status { :pending }

    trait :notes do
      target_resource { 'notes' }
    end

    trait :running do
      status { :running }
    end

    trait :completed do
      status { :completed }
    end

    trait :failed do
      status { :failed }
    end
  end
end
