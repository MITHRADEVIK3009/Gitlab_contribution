# frozen_string_literal: true

FactoryBot.define do
  factory :bounty, class: 'Bounties::Bounty' do
    issue
    user
  end
end
