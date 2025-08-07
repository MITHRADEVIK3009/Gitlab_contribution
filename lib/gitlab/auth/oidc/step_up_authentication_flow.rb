# frozen_string_literal: true

module Gitlab
  module Auth
    module Oidc
      class StepUpAuthenticationFlow
        STATE_REQUESTED = :requested
        STATE_SUCCEEDED = :succeeded
        STATE_FAILED = :failed
        STATE_EXPIRED = :expired

        attr_reader :session, :provider, :scope

        def initialize(session:, provider:, scope:)
          @session = session
          @provider = provider
          @scope = scope
        end

        def requested?
          state.to_s == STATE_REQUESTED.to_s
        end

        def succeeded?
          return false if expired?

          state.to_s == STATE_SUCCEEDED.to_s
        end

        def rejected?
          state.to_s == STATE_FAILED.to_s
        end

        def expired?
          # Return true if already marked as expired
          return true if state.to_s == STATE_EXPIRED.to_s

          # Only check expiration for succeeded state
          return false unless state.to_s == STATE_SUCCEEDED.to_s

          check_and_save_if_step_up_auth_expired!

          state.to_s == STATE_EXPIRED.to_s
        end

        def enabled_by_config?
          ::Gitlab::Auth::Oidc::StepUpAuthentication.enabled_for_provider?(provider_name: provider, scope: scope)
        end

        def evaluate!(oidc_id_token_claims)
          oidc_id_token_claims =
            ::Gitlab::Auth::Oidc::StepUpAuthentication.slice_relevant_id_token_claims(
              oauth_raw_info: oidc_id_token_claims,
              provider: provider,
              scope: scope
            )

          if conditions_fulfilled?(oidc_id_token_claims)
            succeed!(oidc_id_token_claims)
          else
            fail!
          end
        end

        def request!
          update_session_state(STATE_REQUESTED)
        end

        def succeed!(oidc_id_token_claims = nil)
          update_session_state(STATE_SUCCEEDED)
          update_expiration_data(oidc_id_token_claims) if oidc_id_token_claims
        end

        def fail!
          update_session_state(STATE_FAILED)
        end

        def expire!
          update_session_state(STATE_EXPIRED)
        end

        # Checks if this step-up authentication session has expired
        # and automatically transitions to expired state if needed
        #
        # @return [Boolean] true if the session has expired, false otherwise
        def check_and_save_if_step_up_auth_expired!
          return false unless provider_scope_session_data
          return false unless state.to_s == STATE_SUCCEEDED.to_s

          ::Gitlab::Auth::Oidc::StepUpSessionExpiryValidator
            .session_expired?(provider_scope_session_data)
            .tap do |is_expired|
              # If the session is expired but state is not yet expired, transition to expired
              expire! if is_expired
            end
        end

        private

        def state
          provider_scope_session_data&.[]('state').to_s.presence
        end

        def provider_scope_session_data
          omniauth_step_up_auth_session_data&.[](provider.to_s)&.[](scope.to_s)
        end

        def update_session_state(new_state)
          omniauth_step_up_auth_session_data[provider.to_s] ||= {}
          omniauth_step_up_auth_session_data[provider.to_s][scope.to_s] ||= {}
          omniauth_step_up_auth_session_data[provider.to_s][scope.to_s]['state'] = new_state.to_s
        end

        # Updates session with expiration data from OIDC ID token claims
        #
        # @param oidc_id_token_claims [Hash] the OIDC ID token claims containing expiration info
        def update_expiration_data(oidc_id_token_claims)
          return unless oidc_id_token_claims

          expiration_data = extract_expiration_data({ raw_info: oidc_id_token_claims })
          omniauth_step_up_auth_session_data[provider.to_s][scope.to_s].merge!(expiration_data)
        end

        # Extracts expiration data from OAuth extra metadata
        #
        # @param oauth_extra_metadata [Hash] OAuth response metadata containing ID token
        # @return [Hash] expiration data including exp timestamp and calculated values
        def extract_expiration_data(oauth_extra_metadata)
          id_token_payload = oauth_extra_metadata[:raw_info] || {}
          exp_timestamp = id_token_payload['exp']

          return {} unless exp_timestamp.present? && exp_timestamp.is_a?(Numeric)

          {
            'exp_timestamp' => exp_timestamp,
            'session_expires_at' => Time.at(exp_timestamp).iso8601,
            'clock_skew_allowance' => ::Gitlab::Auth::Oidc::StepUpSessionExpiryValidator::DEFAULT_CLOCK_SKEW_ALLOWANCE
          }
        end

        def omniauth_step_up_auth_session_data
          ::Gitlab::Auth::Oidc::StepUpAuthentication.omniauth_step_up_auth_session_data(session)
        end

        def conditions_fulfilled?(oidc_id_token_claims)
          ::Gitlab::Auth::Oidc::StepUpAuthentication
            .conditions_fulfilled?(oauth_extra_metadata: oidc_id_token_claims, provider: provider, scope: scope)
        end
      end
    end
  end
end
