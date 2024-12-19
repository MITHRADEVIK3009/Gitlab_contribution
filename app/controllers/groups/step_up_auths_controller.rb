# frozen_string_literal: true

module Groups
  class StepUpAuthsController < Groups::ApplicationController
    include InternalRedirect

    before_action :authenticate_user!
    skip_before_action :enforce_step_up_auth_for_namespace

    feature_category :system_access

    def new
      # Check if step-up auth has already succeeded and redirect to stored location
      return unless step_up_auth_flow_succeeded?(@group)

      redirect_path = stored_location_for(:redirect) || group_path(@group)
      redirect_to redirect_path, notice: _('Step-up authentication successful')
    end

    private

    def step_up_auth_flow_succeeded?(namespace)
      ::Gitlab::Auth::Oidc::StepUpAuthentication.build_flow(
        provider: namespace.namespace_settings&.step_up_auth_required_oauth_provider,
        session: session,
        scope: ::Gitlab::Auth::Oidc::StepUpAuthentication::STEP_UP_AUTH_SCOPE_NAMESPACE
      ).succeeded?
    end
  end
end
