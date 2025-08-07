# frozen_string_literal: true

module Gitlab
  module Auth
    module Oidc
      # Validates expiration of step-up authentication sessions based on ID token exp claims
      #
      # This validator handles time-based expiration for step-up authentication sessions
      # using OIDC ID token exp claims.
      class StepUpSessionExpiryValidator
        class << self
          # Validates if a step-up authentication session has expired
          #
          # @param session_data [Hash] the session data containing expiration information
          # @return [Boolean] true if the session has expired, false otherwise
          def session_expired?(session_data)
            return false unless session_data.is_a?(Hash)

            exp_timestamp = session_data['exp_timestamp']
            return false unless exp_timestamp.present?

            current_time = Time.current.to_i

            # Token expired if current time exceeds exp timestamp
            current_time > exp_timestamp
          end

          # Validates expiration and returns detailed validation result
          #
          # @param session_data [Hash] the session data containing expiration information
          # @return [Hash] validation result with status and details
          def validate_expiration(session_data)
            return validation_result(false, 'No session data provided') unless session_data.is_a?(Hash)

            exp_timestamp = session_data['exp_timestamp']
            return validation_result(false, 'No expiration timestamp in session') unless exp_timestamp.present?

            current_time = Time.current.to_i
            expired = current_time > exp_timestamp

            details = {
              current_time: current_time,
              exp_timestamp: exp_timestamp,
              expires_at: Time.at(exp_timestamp).iso8601,
              time_until_expiry: (exp_timestamp - current_time)
            }

            validation_result(expired, expired ? 'Session expired' : 'Session valid', details)
          end

          private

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
