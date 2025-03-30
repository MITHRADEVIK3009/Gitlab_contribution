# frozen_string_literal: true

FactoryBot.define do
  factory :note_bulk_operation, class: 'BulkOperations::NoteBulkOperation' do
    association :bulk_operation, factory: :notes_bulk_operation
    association :note
  end
end
