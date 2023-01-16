# frozen_string_literal: true

FactoryBot.define do
  factory :ci_group_encryption_key, class: 'Ci::GroupEncryptionKey' do
    sequence(:secret) { |n| "TOP_SECRET_GROUP_ENCRYPTION_KEY_#{n}" }

    group factory: :group
  end
end
