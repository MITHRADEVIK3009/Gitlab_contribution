# frozen_string_literal: true

# == EnforcesStepUpAuthentication
#
# Controller concern to enforce step-up authentication requirements
module EnforcesStepUpAuthentication
  extend ActiveSupport::Concern

  included do
    before_action :check_current_user_auth_mode, except: [:route_not_found] # rubocop:disable Rails/LexicallyScopedActionFilter -- As part of the POC
  end

  def check_current_user_auth_mode
    namespace = step_up_auth_protected_namespace

    return if Feature.disabled?(:omniauth_step_up_auth_for_group_scope, namespace)

    return if namespace.blank? || namespace.require_step_up_authentication_through_omniauth_provider.blank?

    step_up_auth_required_extra_values = step_up_auth_required_extra_values(
      namespace.require_step_up_authentication_through_omniauth_provider, :group_scope)
    return if step_up_auth_required_extra_values.blank?

    auth_mode_metadata = Gitlab::Auth::CurrentUserMode.new(current_user, request.session).get_auth_mode_metadata
    if auth_mode_metadata[:provider] == namespace.require_step_up_authentication_through_omniauth_provider &&
        required_extra_values_included_in_session_data?(
          session_data: auth_mode_metadata[:provider_extra_values],
          required_extra_values: step_up_auth_required_extra_values)

      return
    end

    # Include the information where to redirect after the successful step-up authentication
    store_location_for(:redirect, request.fullpath)

    redirect_to(
      profile_step_up_auth_path,
      notice: format(
        _(
          'Step-up authentication required. ' \
            'Current auth context: %{current_auth_mode} . ' \
            'Expected auth context: %{expected_auth_mode}'
        ),
        current_auth_mode: auth_mode_metadata[:provider_extra_values].to_h,
        expected_auth_mode: step_up_auth_required_extra_values.to_h
      )
    )
  end

  def step_up_auth_protected_namespace
    raise 'Not implemented'
  end

  def step_up_auth_required_extra_values(provider_name, scope)
    provider_config = Gitlab::Auth::OAuth::Provider.config_for(provider_name)
    provider_config_for_scope = provider_config.fetch('step_up_auth', {})[scope]

    provider_config_for_scope&.dig('required_extra_values')
  end

  def required_extra_values_included_in_session_data?(session_data:, required_extra_values:)
    session_data = {} if session_data.blank?
    required_extra_values = {} if required_extra_values.blank?

    session_data >= required_extra_values
  end
end
