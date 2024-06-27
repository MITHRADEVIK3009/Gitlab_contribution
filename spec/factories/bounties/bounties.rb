# frozen_string_literal: true

FactoryBot.define do
  factory :bounties, class: 'Bounties::Bounty' do
    issue
    user
  end
end
