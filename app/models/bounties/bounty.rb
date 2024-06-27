# frozen_string_literal: true

module Bounties
  class Bounty < ApplicationRecord
    belongs_to :issue
    belongs_to :user

    validates :issue, presence: true
    validates :user, presence: true
  end
end
