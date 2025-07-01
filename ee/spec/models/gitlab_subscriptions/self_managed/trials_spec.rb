# frozen_string_literal: true

require 'spec_helper'

RSpec.describe GitlabSubscriptions::SelfManaged::Trials, feature_category: :subscription_management do
  describe 'constants' do
    it 'defines DUO_WITH_AMAZON_Q trial type' do
      expect(described_class::DUO_WITH_AMAZON_Q).to eq('duo_with_amazon_q')
    end

    it 'defines ULTIMATE_WITH_DUO_ENTERPRISE trial type' do
      expect(described_class::ULTIMATE_WITH_DUO_ENTERPRISE).to eq('ultimate_with_gitlab_duo_enterprise')
    end

    it 'includes all trial types in TRIAL_TYPES array' do
      expect(described_class::TRIAL_TYPES).to contain_exactly(
        'ultimate_with_gitlab_duo_enterprise',
        'duo_with_amazon_q'
      )
    end

    it 'freezes TRIAL_TYPES array' do
      expect(described_class::TRIAL_TYPES).to be_frozen
    end
  end

  describe '.valid_trial_type?' do
    it 'returns true for valid trial types' do
      expect(described_class.valid_trial_type?('duo_with_amazon_q')).to be true
      expect(described_class.valid_trial_type?('ultimate_with_gitlab_duo_enterprise')).to be true
    end

    it 'returns false for invalid trial types' do
      expect(described_class.valid_trial_type?('invalid_trial_type')).to be false
      expect(described_class.valid_trial_type?(nil)).to be false
      expect(described_class.valid_trial_type?('')).to be false
    end
  end
end
