# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Ci::Config::Entry::AwsSsmParameterStore::Secret do
  let(:entry) { described_class.new(config) }

  describe 'validation' do
    before do
      entry.compose!
    end

    context 'when entry config value is correct' do
      let(:hash_config) do
        {
          name: 'production/db/password',
          region: 'us-east-1',
          role_arn: 'arn:aws:iam::123456789012:role/role-name',
          role_session_name: 'session-name'
        }
      end

      let(:hash_config_minimal) do
        {
          name: 'production/db/password'
        }
      end

      context 'when config is a hash' do
        let(:config) { hash_config }

        describe '#value' do
          it 'returns AWS ParameterStore configuration' do
            expect(entry.value).to eq(hash_config)
          end
        end

        describe '#valid?' do
          it 'is valid' do
            expect(entry).to be_valid
          end
        end
      end

      context 'when config is a string' do
        let(:config) { 'production/db/password' }

        describe '#value' do
          it 'returns AWS ParameterStore secret configuration' do
            expect(entry.value).to eq(hash_config_minimal)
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

  context 'when entry value is not correct' do
    describe '#errors' do
      context 'when there is an unknown key present' do
        let(:config) { { foo: :bar } }

        it 'reports error' do
          expect(entry.errors)
            .to include 'hash strategy config contains unknown keys: foo'
        end
      end

      context 'when name is not present' do
        let(:config) { {} }

        it 'reports error' do
          puts entry.errors
          expect(entry.errors)
            .to include 'hash strategy name can\'t be blank'
        end
      end

      context 'when name is is empty' do
        let(:config) { { name: "" } }

        it 'reports error' do
          expect(entry.errors)
            .to include 'hash strategy name can\'t be blank'
        end
      end

      context 'when optional values are blank' do
        let(:config) do
          {
            name: 'production/db/password',
            region: '',
            role_arn: '',
            role_session_name: ''
          }
        end

        it 'reports error' do
          [
            "hash strategy region can't be blank",
            "hash strategy role arn can't be blank",
            "hash strategy role session name can't be blank"
          ].each do |error|
            expect(entry.errors).to include error
          end
        end
      end
    end
  end
end
