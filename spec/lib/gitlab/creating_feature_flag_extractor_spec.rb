# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::CreatingFeatureFlagExtractor, feature_category: :feature_flags do
  describe '#extract_feature_flag_names' do
    context 'when description contains valid feature flag references' do
      it 'extracts and returns unique feature flag names' do
        description = "create ^flag1"
        extractor = described_class.new(description)

        expect(extractor.extract_feature_flag_names).to contain_exactly('flag1')
      end
    end

    context 'when description is nil' do
      it 'returns an empty array' do
        extractor = described_class.new(nil)

        expect(extractor.extract_feature_flag_names).to eq([])
      end
    end

    context 'when description does not contain any feature flag references' do
      it 'returns an empty array' do
        extractor = described_class.new("This MR does not include any feature flags.")

        expect(extractor.extract_feature_flag_names).to eq([])
      end
    end

    context 'when feature flag names exceed the truncation limit' do
      let(:long_flag_name) { 'a' * 100 } # A flag name longer than 63 characters
      let(:description) { "This MR introduces a long feature flag: create ^#{long_flag_name}" }

      it 'truncates the feature flag names to 63 characters' do
        extractor = described_class.new(description)

        extracted_flags = extractor.extract_feature_flag_names
        expect(extracted_flags.first.length).to eq(63)
        expect(extracted_flags.first).to eq(long_flag_name.truncate(63, omission: ''))
      end
    end

    context 'when description contains duplicate feature flag references' do
      let(:description) { "This MR introduces duplicate feature flags: Created ^flag1, creating ^flag1" }

      it 'returns unique feature flag names' do
        extractor = described_class.new(description)

        expect(extractor.extract_feature_flag_names).to contain_exactly('flag1')
      end
    end
  end
end
