# frozen_string_literal: true

# Provides a base class for Admin controllers to subclass
#
# Automatically sets the layout and ensures an administrator is logged in
class Admin::ApplicationController < ApplicationController
  include EnforcesAdminAuthentication

  before_action :check_current_user_auth_mode

  layout 'admin'

  def check_current_user_auth_mode
    # This will be defined by the GitLab config
    allowed_acr_values = ['gold']

    return if allowed_acr_values.include?(session[:current_user_auth_mode][:authentication_context_class])

    current_user_mode.disable_admin_mode!
    redirect_to(
      new_admin_session_path,
      notice: _('Re-authentication with higher authentication context required')
    )
  end
end

Admin::ApplicationController.prepend_mod_with('Admin::ApplicationController')
