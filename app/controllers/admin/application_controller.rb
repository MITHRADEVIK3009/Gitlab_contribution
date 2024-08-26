# frozen_string_literal: true

# Provides a base class for Admin controllers to subclass
#
# Automatically sets the layout and ensures an administrator is logged in
class Admin::ApplicationController < ApplicationController
  include EnforcesAdminAuthentication

  before_action :check_current_user_auth_mode

  layout 'admin'

  def check_current_user_auth_mode
    return if Feature.disabled?(:omniauth_step_up_auth_admin_mode, current_user)

    auth_mode_metadata = current_user_mode.get_auth_mode_metadata
    return if auth_mode_metadata.blank? || auth_mode_metadata[:provider].blank?

    step_up_auth_required_extra_values = step_up_auth_required_extra_values(auth_mode_metadata[:provider], :admin_mode)
    return if step_up_auth_required_extra_values.blank?

    return if required_extra_values_included_in_session_data?(
      session_data: auth_mode_metadata[:provider_extra_values],
      required_extra_values: step_up_auth_required_extra_values)

    current_user_mode.disable_admin_mode!
    redirect_to(
      new_admin_session_path,
      notice: format(
        _(
          'Re-authentication with authentication context required. ' \
            'Current auth context: %{current_auth_mode} . ' \
            'Expected auth context: %{expected_auth_mode}'
        ),
        current_auth_mode: auth_mode_metadata[:provider_extra_values].to_h,
        expected_auth_mode: step_up_auth_required_extra_values.to_h
      )
    )
  end

  private

  def step_up_auth_required_extra_values(provider_name, scope)
    provider_config = Gitlab::Auth::OAuth::Provider.config_for(provider_name)
    provider_config_for_scope = provider_config.fetch('step_up_auth', {})[scope]

    provider_config_for_scope&.dig('enabled') &&
      provider_config_for_scope&.dig('required_extra_values')
  end

  def required_extra_values_included_in_session_data?(session_data:, required_extra_values:)
    session_data = {} if session_data.blank?
    required_extra_values = {} if required_extra_values.blank?

    session_data >= required_extra_values
  end
end

Admin::ApplicationController.prepend_mod_with('Admin::ApplicationController')
