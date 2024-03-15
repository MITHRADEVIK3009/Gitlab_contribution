# frozen_string_literal: true

module Groups
  module BetaProgram
    class DisableService < ::Groups::BaseService
      def execute
        group.namespace_settings.update!(experiment_features_enabled: false)
      end
    end
  end
end
