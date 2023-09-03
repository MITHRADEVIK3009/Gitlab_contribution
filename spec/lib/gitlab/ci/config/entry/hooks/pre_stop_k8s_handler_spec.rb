# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Ci::Config::Entry::Hooks::PreStopK8sHandler, feature_category: :continuous_integration do
  subject(:entry) { described_class.new(config) }

  before do
    entry.compose!
  end

  describe 'validations' do
    context 'when passing a valid exec handler' do
      let(:config) { { exec: ['ls'] } }

      it { is_expected.to be_valid }
    end

    context 'when passing a valid http_get handler' do
      let(:config) { { http_get: { port: 80 } } }

      it { is_expected.to be_valid }
    end

    context 'when passing a valid tcp socket handler' do
      let(:config) { { tcp_socket: { port: 80, host: "127.0.0.1" } } }

      it { is_expected.to be_valid }
    end

    context 'when passing more than one valid handler' do
      let(:config) { { exec: ['ls'], tcp_socket: { port: 100, host: "127.0.0.1" } } }

      it { is_expected.not_to be_valid }
    end

    context 'when passing an invalid hook' do
      let(:config) { { x_get_something: ['ls'] } }

      it { is_expected.not_to be_valid }
    end

    context 'when entry config is not a hash' do
      let(:config) { 'ls' }

      it { is_expected.not_to be_valid }
    end
  end

  describe '#value' do
    let(:config) { { exec: ['ls'] } }

    it 'returns a hash' do
      expect(entry.value).to eq(config)
    end
  end
end
