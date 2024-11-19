# frozen_string_literal: true

# == Enforcesstep_upAuthentication
#
# Controller concern to enforce that users are authenticated as step_ups
#
# Upon inclusion, adds `authenticate_step_up!` as a before_action
#
module EnforcesStepUpAuthentication
  extend ActiveSupport::Concern

  included do
    include CheckStepUpAuthentication

    before_action :check_step_up_authentication_succeeded
  end

  def check_step_up_authentication_succeeded
    return if Feature.disabled?(:omniauth_step_up_auth_for_admin_mode, current_user)

    return unless session.key?(:omniauth_step_up_auth)
    return if session.dig(:omniauth_step_up_auth, :step_up_auth_authenticated)

    current_user_mode.disable_admin_mode! if current_user_mode.admin_mode?
    redirect_to(new_admin_session_path, notice: "Step-up auth not successful")
  end
end
