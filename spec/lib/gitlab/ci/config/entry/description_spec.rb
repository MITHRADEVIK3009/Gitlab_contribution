# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Ci::Config::Entry::Description, feature_category: :pipeline_composition do
  let(:entry) { described_class.new(config) }

  describe 'validation' do
    context 'when description config value is correct' do
      let(:config) { rand(36**127).to_s(36) }

      describe '#value' do
        it 'returns description value' do
          expect(entry.value).to eq config
        end
      end

      describe '#valid?' do
        it 'is valid' do
          expect(entry).to be_valid
        end
      end
    end

    context 'when entry value is not correct' do
      context 'when description limit is reached' do
        let(:config) { rand(36**128).to_s(36) }

        it 'reports error' do
          expect(entry.errors)
            .to include "description config must be equal or less than the limit of \
#{described_class::DESCRIPTION_LIMIT} characters"
        end
      end
    end
  end
end
