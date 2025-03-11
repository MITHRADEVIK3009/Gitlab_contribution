# frozen_string_literal: true

FactoryBot.define do
  factory :operations_strategy_constraints, class: 'Operations::FeatureFlags::Constraint' do
    association :strategy, factory: :operations_strategy

    trait :array do
      parameters do
        {
          context_name: 'array_context_field',
          operator: 'IN',
          value: %w[value1 value2 value3]
        }
      end
    end

    trait :numeric do
      parameters do
        {
          context_name: 'numeric_field',
          operator: 'NUM_EQ',
          value: 12345
        }
      end
    end

    trait :date do
      parameters do
        {
          context_name: 'date_field',
          operator: 'DATE_AFTER',
          value: DateTime.current
        }
      end
    end

    trait :string do
      parameters do
        {
          context_name: 'string_field',
          operator: 'STR_CONTAINS',
          value: 'a substring'
        }
      end
    end
  end
end
