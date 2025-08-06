# frozen_string_literal: true

module Gitlab
  module Auth
    module Oidc
      # Validates expiration of step-up authentication sessions based on ID token exp claims
      #
      # This validator handles time-based expiration for step-up authentication sessions
      # using OIDC ID token exp claims with clock skew tolerance for distributed systems.
      class StepUpSessionExpiryValidator
        # Default clock skew tolerance in seconds (5 minutes)
        # Accounts for time synchronization differences between IdP and application servers
        DEFAULT_CLOCK_SKEW_ALLOWANCE = 5.minutes.to_i
        class << self
          # Validates if a step-up authentication session has expired
          #
          # @param session_data [Hash] the session data containing expiration information
          # @param clock_skew_allowance [Integer] optional clock skew allowance in seconds
          # @return [Boolean] true if the session has expired, false otherwise
          def session_expired?(session_data, clock_skew_allowance: nil)
            return false unless session_data.is_a?(Hash)

            exp_timestamp = session_data['exp_timestamp']
            return false unless exp_timestamp.present?

            current_time = Time.current.to_i
            allowance = determine_clock_skew_allowance(session_data, clock_skew_allowance)

            # Token expired if current time exceeds exp timestamp plus allowance
            current_time > (exp_timestamp + allowance)
          end

          # Validates expiration and returns detailed validation result
          #
          # @param session_data [Hash] the session data containing expiration information
          # @param clock_skew_allowance [Integer] optional clock skew allowance in seconds
          # @return [Hash] validation result with status and details
          def validate_expiration(session_data, clock_skew_allowance: nil)
            return validation_result(false, 'No session data provided') unless session_data.is_a?(Hash)

            exp_timestamp = session_data['exp_timestamp']
            return validation_result(false, 'No expiration timestamp in session') unless exp_timestamp.present?

            current_time = Time.current.to_i
            allowance = determine_clock_skew_allowance(session_data, clock_skew_allowance)
            effective_expiry = exp_timestamp + allowance
            expired = current_time > effective_expiry

            details = {
              current_time: current_time,
              exp_timestamp: exp_timestamp,
              expires_at: Time.at(exp_timestamp).iso8601,
              clock_skew_allowance: allowance,
              effective_expiry: effective_expiry,
              effective_expires_at: Time.at(effective_expiry).iso8601,
              time_until_expiry: (effective_expiry - current_time)
            }

            validation_result(expired, expired ? 'Session expired' : 'Session valid', details)
          end

          private

          # Determines clock skew allowance from session data or parameter
          #
          # @param session_data [Hash] session data potentially containing clock_skew_allowance
          # @param clock_skew_allowance [Integer, nil] explicit allowance parameter
          # @return [Integer] clock skew allowance in seconds
          def determine_clock_skew_allowance(session_data, clock_skew_allowance)
            return clock_skew_allowance if clock_skew_allowance.present?

            # Check if session data contains stored allowance
            stored_allowance = session_data['clock_skew_allowance']
            return stored_allowance if stored_allowance.present? && stored_allowance.is_a?(Integer)

            DEFAULT_CLOCK_SKEW_ALLOWANCE
          end

          def validation_result(expired, message, details = {})
            {
              expired: expired,
              message: message,
              details: details
            }
          end
        end
      end
    end
  end
end
