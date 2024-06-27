# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Bounties::Bounty, type: :model, feature_category: :team_planning do
  describe 'associations' do
    it { is_expected.to belong_to(:issue).required }
    it { is_expected.to belong_to(:user).required }
  end

  describe 'validations' do
    subject { create(:bounty) }

    it { is_expected.to validate_presence_of(:issue) }
    it { is_expected.to validate_presence_of(:user) }
  end
end
