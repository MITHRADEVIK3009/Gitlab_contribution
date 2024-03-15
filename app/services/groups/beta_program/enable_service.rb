# frozen_string_literal: true

module Groups
  module BetaProgram
    class EnableService < ::Groups::BaseService
      def execute
        group.namespace_settings.update!(experiment_features_enabled: true)
        join_admin_to_program if admin_not_yet_participated?
      end

      private

      def admin_not_yet_participated?
        !current_user.user_preference.enabled_beta_participation
      end

      def join_admin_to_program
        UserPreferences::BetaProgram::EnableService.new(current_user).execute
      end
    end
  end
end
