# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Ci::Config::Entry::Hooks::PreStopK8sHandler::HttpGet::HttpGetHeaderOption, feature_category: :continuous_integration do
  subject(:entry) { described_class.new(config) }

  before do
    entry.compose!
  end

  describe 'validations' do
    context 'when passing a valid config' do
      let(:config) { { name: "header_name_1", value: "header_value_1" } }

      it { is_expected.to be_valid }
    end

    context 'when passing an config without name attribute' do
      let(:config) { { value: "header_value_1" } }

      it { is_expected.not_to be_valid }
    end

    context 'when passing an config without value attribute' do
      let(:config) { { name: "header_value_1" } }

      it { is_expected.not_to be_valid }
    end

    context 'when passing an invalid attribute' do
      let(:config) { { protocol: "udp" } }

      it { is_expected.not_to be_valid }
    end

    context 'when entry config is not a hash' do
      let(:config) { 'ls' }

      it { is_expected.not_to be_valid }
    end
  end

  describe '#value' do
    let(:config) { { name: "header_name_1", value: "header_value_1" } }

    it 'returns key value' do
      expect(entry.value).to match(config)
    end
  end
end
