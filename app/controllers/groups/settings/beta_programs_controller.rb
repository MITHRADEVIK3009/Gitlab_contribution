# frozen_string_literal: true

module Groups
  module Settings
    class BetaProgramsController < Groups::ApplicationController
      feature_category :groups_and_projects

      urgency :medium, [:update]

      def create
        ::Groups::BetaProgram::EnableService.new(group, current_user).execute
        head :ok
      end

      def destroy
        ::Groups::BetaProgram::DisableService.new(group, current_user).execute
        head :ok
      end

      def update
        updating = ::Groups::BetaProgram::UpdateService.new(group, current_user, update_params)
        if updating.execute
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
  end
end
