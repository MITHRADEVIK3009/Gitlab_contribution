# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::OpenPolicyAgent do
  describe '.enabled?' do
    before do
      allow(Settings).to receive(:openpolicyagent).and_return(GitlabSettings::Options.build({ enabled: enabled }))
    end

    subject { described_class.enabled? }

    context 'disabled' do
      let(:enabled) { false }

      it { is_expected.to eq(false) }
    end

    context 'enabled' do
      let(:enabled) { true }

      it { is_expected.to eq(true) }
    end
  end

  describe '.base_url' do
    before do
      allow(Settings).to receive(:openpolicyagent).and_return(GitlabSettings::Options.build({ url: url }))
    end

    subject { described_class.base_url }

    context 'setting' do
      let(:url) { 'https://opa.example.com/v1' }

      it { is_expected.to eq('https://opa.example.com/v1') }
    end
  end

  describe '.well_formed_data_path?' do
    shared_examples 'valid data path' do |path|
      it 'returns correct value' do
        expect(described_class.well_formed_data_path?(path)).to eq(true)
      end
    end

    shared_examples 'invalid data path' do |path|
      it 'returns correct value' do
        expect(described_class.well_formed_data_path?(path)).to eq(false)
      end
    end

    it_behaves_like 'valid data path', 'a0'
    it_behaves_like 'valid data path', 'a/b'

    it_behaves_like 'invalid data path', ''
    it_behaves_like 'invalid data path', '0a'
    it_behaves_like 'invalid data path', 'a.a'
    it_behaves_like 'invalid data path', 'a/0'
    it_behaves_like 'invalid data path', 'a//b'
    it_behaves_like 'invalid data path', '/a/b'
  end

  describe '.data' do
    let(:input) { nil }

    subject { described_class.data(path, input: input) }

    context 'invalid path' do
      let(:path) { '' }

      it 'raises FormatError' do
        expect { subject }.to raise_error(described_class::FormatError)
      end
    end

    context 'valid path' do
      let(:path) { 'hello' }

      before do
        allow(Gitlab::OpenPolicyAgent).to receive(:enabled?).and_return(enabled)
        allow(Gitlab::OpenPolicyAgent).to receive(:base_url).and_return('https://opa.example.com/v1')
      end

      context 'OPA disabled' do
        let(:enabled) { false }

        it 'raises DisabledError' do
          expect { subject }.to raise_error(described_class::DisabledError)
        end
      end

      context 'OPA enabled' do
        let(:enabled) { true }

        before do
          allow(Gitlab::HTTP).to receive(:post) do |path, base_uri:, body:, allow_local_requests:|
            expect(allow_local_requests).to eq(true)
            expect(base_uri).to eq('https://opa.example.com/v1')
            expect(Gitlab::Json.parse(body)).to eq({'input' => input})
            expect(path).to eq('/data/hello')

            double(HTTParty::Response, body: Gitlab::Json.dump(response_body), success?: response_success)
          end
        end

        context 'input' do
          let(:input) { { 'name' => 'Alice' } }
          let(:response_success) { true }
          let(:response_body) { { 'result' => 'Hello, Alice!' } }

          it { is_expected.to eq("Hello, Alice!") }
        end

        context 'no input' do
          let(:response_success) { true }
          let(:response_body) { { 'result' => 'Hello!' } }

          it { is_expected.to eq("Hello!") }
        end

        context 'result' do
          let(:response_success) { true }
          let(:response_body) { { 'result' => 'Hello!' } }

          it { is_expected.to eq("Hello!") }
        end

        context 'no result' do
          let(:response_success) { true }
          let(:response_body) { {} }

          it 'raises UndefinedError' do
            expect { subject }.to raise_error(described_class::UndefinedError)
          end
        end

        context 'failure' do
          let(:response_success) { false }
          let(:response_body) { {} }

          it 'raises RequestError' do
            expect { subject }.to raise_error(described_class::RequestError)
          end
        end
      end
    end
  end
end
