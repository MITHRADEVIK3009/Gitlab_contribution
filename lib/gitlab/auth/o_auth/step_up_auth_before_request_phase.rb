# frozen_string_literal: true

module Gitlab
  module Auth
    module OAuth
      module StepUpAuthBeforeRequestPhase
        # TODO: Extract certain aspects in the StepUpAuthFlowManager
        # Gitlab::Auth::OAuth::StepUpAuthenticationFlowManager.new(session).request_step_up_auth_for(provider,
        #   step_up_auth_scope)
        #
        def self.call(env)
          current_user = current_user_from(env)
          return if current_user.blank?
          return if Feature.disabled?(:omniauth_step_up_auth_for_admin_mode, current_user)

          current_provider = current_provider_from(env)
          step_up_auth_scope = step_up_auth_scope_from(env)

          return if current_provider.blank?
          return if step_up_auth_scope.to_s != 'admin_mode'
          return unless Gitlab::Auth::OAuth::StepUpAuthentication.config_exists_by_name?(
            oauth_provider_name: current_provider, scope: step_up_auth_scope)

          session = session_from(env)
          return if session.nil?

          session['omniauth_step_up_auth'] ||= {}
          session['omniauth_step_up_auth'][current_provider] ||= {}
          session['omniauth_step_up_auth'][current_provider][step_up_auth_scope] ||= {}
          session['omniauth_step_up_auth'][current_provider][step_up_auth_scope][:state] = :requested
        end

        private_class_method def self.current_user_from(env)
          env['warden']&.user
        end

        private_class_method def self.current_provider_from(env)
          env['omniauth.strategy']&.name
        end

        private_class_method def self.step_up_auth_scope_from(env)
          env.dig('rack.request.query_hash', 'step_up_auth_scope')
        end

        private_class_method def self.session_from(env)
          env['rack.session']
        end
      end
    end
  end
end
