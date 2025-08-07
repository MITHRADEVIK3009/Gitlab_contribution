# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Auth::Oidc::StepUpSessionExpiryValidator, feature_category: :system_access do
  describe 'DEFAULT_CLOCK_SKEW_ALLOWANCE' do
    it 'is set to 5 minutes' do
      expect(described_class::DEFAULT_CLOCK_SKEW_ALLOWANCE).to eq(5.minutes.to_i)
    end
  end

  describe '.session_expired?' do
    let(:current_time) { Time.current }
    let(:exp_timestamp) { current_time.to_i + 30.minutes.to_i }

    around do |example|
      travel_to(current_time) { example.run }
    end

    context 'with valid session data' do
      let(:session_data) do
        {
          'exp_timestamp' => exp_timestamp,
          'session_expires_at' => Time.at(exp_timestamp).iso8601
        }
      end

      it 'returns false for non-expired session' do
        expect(described_class.session_expired?(session_data)).to be false
      end

      context 'when session is expired' do
        let(:exp_timestamp) { current_time.to_i - 1.hour.to_i }

        it 'returns true for expired session' do
          expect(described_class.session_expired?(session_data)).to be true
        end
      end

      context 'when session just expired' do
        let(:exp_timestamp) { current_time.to_i - 6.minutes.to_i }

        it 'returns true for sessions expired beyond clock skew tolerance' do
          expect(described_class.session_expired?(session_data)).to be true
        end
      end

      context 'with clock skew tolerance' do
        let(:exp_timestamp) { current_time.to_i - 3.minutes.to_i }

        context 'when session data includes clock_skew_allowance' do
          let(:session_data) do
            {
              'exp_timestamp' => exp_timestamp,
              'session_expires_at' => Time.at(exp_timestamp).iso8601,
              'clock_skew_allowance' => 5.minutes.to_i
            }
          end

          it 'returns false when within clock skew allowance' do
            expect(described_class.session_expired?(session_data)).to be false
          end
        end

        context 'when explicit clock_skew_allowance parameter is provided' do
          let(:session_data) do
            {
              'exp_timestamp' => exp_timestamp,
              'session_expires_at' => Time.at(exp_timestamp).iso8601
            }
          end

          it 'returns false when within explicit allowance' do
            expect(described_class.session_expired?(session_data, clock_skew_allowance: 5.minutes.to_i)).to be false
          end

          it 'returns true when outside explicit allowance' do
            expect(described_class.session_expired?(session_data, clock_skew_allowance: 1.minute.to_i)).to be true
          end
        end

        context 'when session is expired beyond clock skew tolerance' do
          let(:exp_timestamp) { current_time.to_i - 10.minutes.to_i }
          let(:session_data) do
            {
              'exp_timestamp' => exp_timestamp,
              'clock_skew_allowance' => 5.minutes.to_i
            }
          end

          it 'returns true for sessions expired beyond tolerance' do
            expect(described_class.session_expired?(session_data)).to be true
          end
        end
      end
    end

    context 'with invalid session data' do
      it 'returns false for nil session data' do
        expect(described_class.session_expired?(nil)).to be false
      end

      it 'returns false for non-hash session data' do
        expect(described_class.session_expired?('invalid')).to be false
      end

      it 'returns false for session data without exp_timestamp' do
        expect(described_class.session_expired?({})).to be false
      end

      it 'returns false for session data with nil exp_timestamp' do
        expect(described_class.session_expired?({ 'exp_timestamp' => nil })).to be false
      end

      it 'returns false for session data with empty exp_timestamp' do
        expect(described_class.session_expired?({ 'exp_timestamp' => '' })).to be false
      end
    end
  end

  describe '.validate_expiration' do
    let(:current_time) { Time.current }
    let(:exp_timestamp) { current_time.to_i + 30.minutes.to_i }

    around do |example|
      travel_to(current_time) { example.run }
    end

    context 'with valid non-expired session' do
      let(:session_data) do
        {
          'exp_timestamp' => exp_timestamp,
          'session_expires_at' => Time.at(exp_timestamp).iso8601
        }
      end

      it 'returns detailed validation result' do
        result = described_class.validate_expiration(session_data)

        expect(result).to include(
          expired: false,
          message: 'Session valid',
          details: hash_including(
            current_time: current_time.to_i,
            exp_timestamp: exp_timestamp,
            expires_at: Time.at(exp_timestamp).iso8601,
            clock_skew_allowance: 5.minutes.to_i,
            time_until_expiry: 30.minutes.to_i + 5.minutes.to_i
          )
        )
      end
    end

    context 'with expired session' do
      let(:exp_timestamp) { current_time.to_i - 1.hour.to_i }
      let(:session_data) { { 'exp_timestamp' => exp_timestamp } }

      it 'returns expired validation result' do
        result = described_class.validate_expiration(session_data)

        expect(result).to include(
          expired: true,
          message: 'Session expired',
          details: hash_including(
            current_time: current_time.to_i,
            exp_timestamp: exp_timestamp,
            clock_skew_allowance: 5.minutes.to_i,
            time_until_expiry: -1.hour.to_i + 5.minutes.to_i
          )
        )
      end
    end

    context 'with invalid session data' do
      it 'returns error for nil session data' do
        result = described_class.validate_expiration(nil)

        expect(result).to include(
          expired: false,
          message: 'No session data provided',
          details: {}
        )
      end

      it 'returns error for session without exp_timestamp' do
        result = described_class.validate_expiration({})

        expect(result).to include(
          expired: false,
          message: 'No expiration timestamp in session',
          details: {}
        )
      end
    end

    context 'with clock skew scenarios' do
      let(:exp_timestamp) { current_time.to_i - 3.minutes.to_i }

      context 'when session includes clock_skew_allowance' do
        let(:session_data) do
          {
            'exp_timestamp' => exp_timestamp,
            'clock_skew_allowance' => 5.minutes.to_i
          }
        end

        it 'uses stored allowance and returns valid' do
          result = described_class.validate_expiration(session_data)

          expect(result).to include(
            expired: false,
            message: 'Session valid',
            details: hash_including(
              clock_skew_allowance: 5.minutes.to_i,
              effective_expiry: exp_timestamp + 5.minutes.to_i,
              time_until_expiry: 2.minutes.to_i
            )
          )
        end
      end

      context 'when explicit clock_skew_allowance is provided' do
        let(:session_data) { { 'exp_timestamp' => exp_timestamp } }

        it 'uses explicit allowance and returns valid' do
          result = described_class.validate_expiration(session_data, clock_skew_allowance: 10.minutes.to_i)

          expect(result).to include(
            expired: false,
            message: 'Session valid',
            details: hash_including(
              clock_skew_allowance: 10.minutes.to_i,
              effective_expiry: exp_timestamp + 10.minutes.to_i,
              time_until_expiry: 7.minutes.to_i
            )
          )
        end
      end

      context 'when session is expired beyond clock skew tolerance' do
        let(:exp_timestamp) { current_time.to_i - 10.minutes.to_i }
        let(:session_data) { { 'exp_timestamp' => exp_timestamp } }

        it 'returns expired with default clock skew' do
          result = described_class.validate_expiration(session_data)

          expect(result).to include(
            expired: true,
            message: 'Session expired',
            details: hash_including(
              clock_skew_allowance: 5.minutes.to_i,
              effective_expiry: exp_timestamp + 5.minutes.to_i,
              time_until_expiry: -5.minutes.to_i
            )
          )
        end
      end
    end
  end
end
