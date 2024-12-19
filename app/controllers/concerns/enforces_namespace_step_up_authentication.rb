# frozen_string_literal: true

#
# Enforces step-up authentication requirements for namespaces
#
# This module provides functionality to enforce additional authentication
# requirements for specific namespaces based on their OAuth provider settings.
# It integrates with the OIDC step-up authentication flow to ensure users
# complete the required authentication steps before accessing namespace resources.
#
# @example
#   class Groups::ApplicationController < ApplicationController
#     include EnforcesNamespaceStepUpAuthentication
#
#     before_action :enforce_step_up_auth_for_group
#
#     private
#
#     def enforce_step_up_auth_for_group
#       enforce_step_up_auth_for(@group) if @group
#     end
#   end
module EnforcesNamespaceStepUpAuthentication
  extend ActiveSupport::Concern

  def enforce_step_up_auth_for(namespace)
    return if Feature.disabled?(:omniauth_step_up_auth_for_namespace, namespace)
    return if namespace.blank?
    return if namespace.namespace_settings&.step_up_auth_required_oauth_provider.blank?

    return if step_up_auth_flow_succeeded?(namespace)

    # Store current location to redirect back after successful step-up auth
    # Note: We use the scope :redirect because this scope is the default scope used by the application controller,
    # see https://gitlab.com/gitlab-community/gitlab-org/gitlab/-/blob/master/app/controllers/application_controller.rb#L203
    store_location_for(:redirect, request.fullpath)
    redirect_to new_group_step_up_auth_path(namespace), notice: _('Step-up auth not successful')
  end

  def step_up_auth_flow_succeeded?(namespace)
    ::Gitlab::Auth::Oidc::StepUpAuthentication.build_flow(
      provider: namespace.namespace_settings&.step_up_auth_required_oauth_provider,
      session: session,
      scope: ::Gitlab::Auth::Oidc::StepUpAuthentication::STEP_UP_AUTH_SCOPE_NAMESPACE
    ).succeeded?
  end
end
