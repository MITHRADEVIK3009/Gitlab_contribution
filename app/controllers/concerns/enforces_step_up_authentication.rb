# frozen_string_literal: true

# == Enforces step-up authentication
#
# Controller concern to enforce that users are authenticated as step_ups
#
# Upon inclusion, adds `check_step_up_authentication_succeeded` as a before_action
#
module EnforcesStepUpAuthentication
  extend ActiveSupport::Concern

  included do
    before_action :check_step_up_authentication_succeeded
  end

  def check_step_up_authentication_succeeded
    return if Feature.disabled?(:omniauth_step_up_auth_for_admin_mode, current_user)

    # TODO: Handle when current_user not authenticated
    # return unless respond_to?(:current_user)
    return unless session.key?(:omniauth_step_up_auth)

    return if session[:omniauth_step_up_auth].any? do |_, step_up_auth_state|
      step_up_auth_state.dig(:admin_mode, :state) == :authenticated
    end

    current_user_mode.disable_admin_mode! if current_user_mode.admin_mode?
    redirect_to(new_admin_session_path, notice: "Step-up auth required for this group.")
  end
end
