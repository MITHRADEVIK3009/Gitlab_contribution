# frozen_string_literal: true

module Groups
  module BetaProgram
    class Entity < Grape::Entity
      expose(:enabled) { |group| group.namespace_settings.experiment_features_enabled }
      expose(:beta_program_features, as: :features, using: ::Groups::BetaProgram::FeatureEntity)
    end
  end
end
