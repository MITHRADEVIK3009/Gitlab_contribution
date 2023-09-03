# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Ci::Config::Entry::Hooks::PreStopK8sHandler::TcpSocket, feature_category: :continuous_integration do
  subject(:entry) { described_class.new(config) }

  before do
    entry.compose!
  end

  describe 'validations' do
    context 'when passing a valid port' do
      let(:config) { { port: 80 } }

      it { is_expected.to be_valid }
    end

    context 'when passing a valid port and host' do
      let(:config) { { port: 80, host: "127.0.0.1" } }

      it { is_expected.to be_valid }
    end

    context 'when passing an invalid port' do
      let(:config) { { port: -80 } }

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
    let(:config) { { exec: ['ls'] } }

    it 'returns a hash' do
      expect(entry.value).to eq(config)
    end
  end
end
