# frozen_string_literal: true

##
# == Enforces step-up authentication
#
# Controller concern to enforce that users are authenticated via step-up authentication.
#
# Upon inclusion, adds `check_step_up_auth_state_authenticed` as a before_action
#
# Usage:
#   class Admin::ApplicationController < ApplicationController
#     include EnforcesStepUpAuthentication
#     ...
#   end
#
module EnforcesStepUpAuthentication
  extend ActiveSupport::Concern

  included do
    before_action :check_step_up_auth_requirement
  end

  def check_step_up_auth_requirement
    return unless respond_to?(:current_user)
    return if Feature.disabled?(:omniauth_step_up_auth_for_admin_mode, current_user)
    return if step_up_auth_for_admin_mode_not_required?
    return if step_up_auth_for_admin_mode_authenticated?

    # TODO: Investigate if and why this is necessary
    current_user_mode.disable_admin_mode! if current_user_mode.admin_mode?
    redirect_to(new_admin_session_path, notice: _('Step-up auth not successful'))
  end

  private

  def step_up_auth_for_admin_mode_not_required?
    !Gitlab::Auth::OAuth::StepUpAuthentication.required_for_admin_mode?
  end

  def step_up_auth_for_admin_mode_authenticated?
    (session[:omniauth_step_up_auth] || {}).any? do |_, step_up_auth_state|
      step_up_auth_state&.dig('admin_mode', :state) == :authenticated
    end
  end
end
