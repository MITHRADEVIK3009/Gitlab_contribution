# frozen_string_literal: true

FactoryBot.define do
  factory :notes_bulk_operation, class: 'BulkOperations::NotesBulkOperation' do
    user
    namespace
    uuid { SecureRandom.uuid }
    operation_type { 'create' }
    status { :pending }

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
