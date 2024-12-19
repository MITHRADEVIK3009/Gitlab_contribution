# frozen_string_literal: true

# == Enforces step-up authentication
#
# Controller concern to enforce that users are authenticated as step_ups
#
# Upon inclusion, adds `check_step_up_authentication_succeeded` as a before_action
#
module EnforcesNamespaceStepUpAuthentication
  extend ActiveSupport::Concern

  OAUTH_STEP_UP_AUTH_SCOPE_KEY = :group_scope

  # TODO: Align with naming from two factor auth implementation, e.g. check_step_up_auth_requirement
  def enforce_step_up_auth_for(namespace)
    # TODO: Handle when current_user not authenticated
    # return unless respond_to?(:current_user)
    # TODO: Add feature flag check for the subject current_user
    return if Feature.disabled?(:omniauth_step_up_auth_namespace, namespace)
    return if namespace.blank?
    return if namespace.namespace_settings&.step_up_auth_required_oauth_provider.blank?

    # TODO: Extract this in a separate service object
    return if session.dig(:omniauth_step_up_auth, namespace.namespace_settings&.step_up_auth_required_oauth_provider,
      OAUTH_STEP_UP_AUTH_SCOPE_KEY, :state) == :authenticated

    # TODO: Store current location for redirect after successful step-up auth
    redirect_to new_group_step_up_auth_path(namespace)
  end

  # Step 1: Check if group is step-up auth protected
  # If no then we can return
  # If yes then we need to check if the user is authenticated as a step-up
  # If yes then we can return as well because nothing needs to be done
  # If no then we need to redirect to the step-up auth provider
end
