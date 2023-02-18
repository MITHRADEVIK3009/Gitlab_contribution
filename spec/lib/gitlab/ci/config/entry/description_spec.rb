# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Ci::Config::Entry::Description, feature_category: :build do
  let(:entry) { described_class.new(config) }

  describe 'validation' do
    context 'when description config value is correct' do
      let(:config) { Array.new(50) { (0...(rand(10))).map { ('a'..'z').to_a[rand(26)] }.join }.join(" ") }

      describe '#value' do
        it 'return description value' do
          expect(entry.value).to eq config
        end
      end

      describe '#valid?' do
        it 'is valid' do
          expect(entry).to be_valid
        end
      end
    end
  end
end
