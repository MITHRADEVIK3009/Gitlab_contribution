# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Ci::Config::Entry::AwsSecretsManager::Secret, feature_category: :secrets_management do
  let(:entry) { described_class.new(config) }

  before do
    entry.compose!
  end

  describe 'validations' do
    context 'when all config value is correct' do
      let(:config) do
        {
          secret_id: 'name',
          version_id: 'a1b2c3d4-5678-90ab-cdef-EXAMPLEaaaaa',
          version_stage: 'AWSCURRENT',
          region: 'us-west-2'
        }
      end

      it { expect(entry).to be_valid }
    end

    context 'when secret_id is nil' do
      let(:config) do
        {
          secret_id: nil,
          version_id: 'a1b2c3d4-5678-90ab-cdef-EXAMPLEaaaaa',
          version_stage: 'AWSCURRENT',
          region: 'us-west-2'
        }
      end

      it { expect(entry).not_to be_valid }

      it 'reports error' do
        expect(entry.errors)
          .to include 'secret secret_id can\'t be blank'
      end
    end

    context 'when secret_id is not string' do
      let(:config) do
        {
          secret_id: 5,
          version_id: 'a1b2c3d4-5678-90ab-cdef-EXAMPLEaaaaa',
          version_stage: 'AWSCURRENT',
          region: 'us-west-2'
        }
      end

      it { expect(entry).not_to be_valid }

      it 'reports error' do
        expect(entry.errors)
          .to include 'secret secret_id should be a string'
      end
    end

    context 'when version_id is not string' do
      let(:config) do
        {
          secret_id: 'name',
          version_id: 1,
          version_stage: 'AWSCURRENT',
          region: 'us-west-2'
        }
      end

      it { expect(entry).not_to be_valid }

      it 'reports error' do
        expect(entry.errors)
          .to include 'secret version_id should be a string'
      end
    end

    context 'when version_stage is not string' do
      let(:config) do
        {
          secret_id: 'name',
          version_id: 'a1b2c3d4-5678-90ab-cdef-EXAMPLEaaaaa',
          version_stage: 1,
          region: 'us-west-2'
        }
      end

      it { expect(entry).not_to be_valid }

      it 'reports error' do
        expect(entry.errors)
          .to include 'secret version_stage should be a string'
      end
    end

    context 'when region is not a string' do
      let(:config) do
        {
          secret_id: 'name',
          version_id: 'a1b2c3d4-5678-90ab-cdef-EXAMPLEaaaaa',
          version_stage: 'AWSCURRENT',
          region: 1
        }
      end

      it { expect(entry).not_to be_valid }

      it 'reports error' do
        expect(entry.errors)
          .to include 'secret region should be a string'
      end
    end

    context 'when optional config is not defined' do
      let(:config) do
        {
          secret_id: 'name',
          version_id: nil,
          version_stage: nil,
          region: nil
        }
      end

      it { expect(entry).to be_valid }
    end

    context 'when optional config is partially defined' do
      let(:config) do
        {
          secret_id: 'name',
          version_id: nil,
          version_stage: nil,
          region: 'us-west-2'
        }
      end

      it { expect(entry).to be_valid }
    end

    context 'when there is an unknown key present' do
      let(:config) { { foo: :bar } }

      it { expect(entry).not_to be_valid }

      it 'reports error' do
        expect(entry.errors)
          .to include 'secret config contains unknown keys: foo'
      end
    end

    context 'when config is not a hash' do
      let(:config) { "" }

      it { expect(entry).not_to be_valid }

      it 'reports error' do
        expect(entry.errors)
          .to include 'secret config should be a hash'
      end
    end
  end

  describe '#value' do
    context 'when config is valid' do
      let(:config) do
        {
          secret_id: 'name',
          version_id: 'a1b2c3d4-5678-90ab-cdef-EXAMPLEaaaaa',
          version_stage: 'AWSCURRENT',
          region: 'us-west-2'
        }
      end

      it 'returns config' do
        expect(entry.value).to eq(config)
      end
    end
  end
end
