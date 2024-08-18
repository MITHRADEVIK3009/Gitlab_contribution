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
    step_up_auth_extra_conditions = step_up_auth_extra_conditions(auth_mode_metadata[:provider], :admin_mode)
    return if auth_mode_metadata[:provider_extra_values] >= step_up_auth_extra_conditions

    current_user_mode.disable_admin_mode!
    redirect_to(
      new_admin_session_path,
      notice: _('Re-authentication with higher authentication context required')
    )
  end

  private

  def step_up_auth_extra_conditions(provider_name, scope)
    provider_config = Gitlab::Auth::OAuth::Provider.config_for(provider_name)
    provider_config_for_scope = provider_config.fetch('step_up_auth', {})[scope]
    return {} unless provider_config_for_scope&.fetch('enabled', false)

    provider_config_for_scope.fetch('required_extra_values', nil)
  end

  def compare_auth_mode(current_user_mode_session_data, step_up_auth_extra_conditions)
    return false unless current_user_mode_session_data || step_up_auth_extra_conditions

    current_user_mode_session_data >= step_up_auth_extra_conditions
  end
end

Admin::ApplicationController.prepend_mod_with('Admin::ApplicationController')
