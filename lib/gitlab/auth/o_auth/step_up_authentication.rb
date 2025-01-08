# frozen_string_literal: true

module Gitlab
  module Auth
    module OAuth
      module StepUpAuthentication
        def self.required_for_admin_mode?
          oauth_providers.any? { |provider| config_exists_by_name?(oauth_provider_name: provider, scope: :admin_mode) }
        end

        def self.authenticated_for_admin_mode?(session)
          (session[:omniauth_step_up_auth] || {}).any? do |_, step_up_auth_state|
            step_up_auth_state&.dig(:admin_mode, :state) == :authenticated
          end
        end

        def self.config_exists?(oauth:, scope: :admin_mode)
          get_id_token_claims_required_conditions(oauth.provider, scope).present? ||
            get_id_token_claims_included_conditions(oauth.provider, scope).present?
        end

        def self.config_exists_by_name?(oauth_provider_name:, scope: :admin_mode)
          get_id_token_claims_required_conditions(oauth_provider_name, scope).present? ||
            get_id_token_claims_included_conditions(oauth_provider_name, scope).present?
        end

        def self.conditions_fulfilled?(oauth:, scope: :admin_mode)
          included_conditions_fulfilled?(oauth: oauth, scope: scope) ||
            required_conditions_fulfilled?(oauth: oauth, scope: scope)
        end

        def self.get_id_token_claims_required_conditions(provider_name, scope)
          config_oauth_provider(provider_name)&.dig('step_up_auth', scope.to_s, 'id_token', 'required')
        end

        def self.get_id_token_claims_included_conditions(provider_name, scope)
          config_oauth_provider(provider_name)&.dig('step_up_auth', scope.to_s, 'id_token', 'included')
        end

        def self.config_oauth_provider(provider_name)
          Gitlab::Auth::OAuth::Provider.config_for(provider_name)
        end

        def self.included_conditions_fulfilled?(oauth:, scope: :admin_mode)
          id_token_claims_included_conditions = get_id_token_claims_included_conditions(oauth.provider, scope)
          return false if id_token_claims_included_conditions.blank?

          oauth_extra_raw_info = oauth.extra.raw_info.presence || {}

          id_token_claims_included_conditions.all? do |id_token_claim_key, id_token_claim_included_value|
            oauth_extra_raw_info_value = oauth_extra_raw_info[id_token_claim_key]
            next false if oauth_extra_raw_info_value.blank?

            oauth_extra_raw_info_value.in?(Array.wrap(id_token_claim_included_value))
          end
        end

        def self.required_conditions_fulfilled?(oauth:, scope: :admin_mode)
          id_token_claims_required_conditions = get_id_token_claims_required_conditions(oauth.provider, scope)
          return false if id_token_claims_required_conditions.blank?

          oauth_extra_raw_info = oauth.extra.raw_info.presence || {}

          oauth_extra_raw_info >= id_token_claims_required_conditions
        end

        private_class_method def self.oauth_providers
          Gitlab::Auth::OAuth::Provider.providers || []
        end
      end
    end
  end
end
