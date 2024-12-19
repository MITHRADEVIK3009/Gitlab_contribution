class Groups::StepUpAuthsController < Groups::ApplicationController
  before_action :authenticate_user!
  skip_before_action :enforce_step_up_auth_for_namespace

  feature_category :system_access

  def new; end
end
