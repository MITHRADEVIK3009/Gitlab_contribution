# frozen_string_literal: true

class Profiles::BetaProgramsController < Profiles::ApplicationController
  feature_category :user_profile

  urgency :medium, [:update]

  def create
    ::UserPreferences::BetaProgram::EnableService.new(current_user).execute
    head :ok
  end

  def destroy
    ::UserPreferences::BetaProgram::DisableService.new(current_user).execute
    head :ok
  end

  def show; end

  def update
    updating = ::UserPreferences::BetaProgram::UpdateService.new(current_user)
    if updating.execute(update_params)
      head :ok
    else
      head :unprocessable_entity
    end
  end

  private

  def update_params
    params.permit(features: [])
  end
end
