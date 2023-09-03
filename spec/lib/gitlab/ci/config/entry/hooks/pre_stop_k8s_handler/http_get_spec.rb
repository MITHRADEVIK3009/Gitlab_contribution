# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Ci::Config::Entry::Hooks::PreStopK8sHandler::HttpGet, feature_category: :continuous_integration do
  subject(:entry) { described_class.new(config) }

  before do
    entry.compose!
  end

  describe 'validations' do
    context 'when passing a valid port' do
      let(:config) { { port: 80 } }

      it { is_expected.to be_valid }
    end

    context 'when passing a valid http header' do
      let(:config) do
        { port: 80,
          http_headers: [
            { name: "header_1", value: "header_value_1" }
          ] }
      end

      it { is_expected.to be_valid }
    end

    context 'when passing two valid http headers' do
      let(:config) do
        { port: 80,
          http_headers: [
            { name: "header_1", value: "header_value_1" },
            { name: "header_2", value: "header_value_2" }
          ] }
      end

      it { is_expected.to be_valid }
    end

    context 'when passing valid optional attributes' do
      let(:config) do
        { port: 80,
          host: "127.0.0.1",
          path: "/var/www/html/",
          scheme: "http",
          http_headers: [
            { name: "header_1", value: "header_value_1" },
            { name: "header_2", value: "header_value_2" }
          ] }
      end

      it { is_expected.to be_valid }
    end

    context 'when passing a wrong port' do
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
