# frozen_string_literal: true

module Groups
  module BetaProgram
    class FeatureEntity < Grape::Entity
      include Gitlab::Routing

      expose :feature_id
      expose :information
      expose :enabled
      # expose(:enable_path) { |feature| profile_beta_program_feature_enable_path(feature.feature_id) }
      # expose(:disable_path) { |feature| profile_beta_program_feature_disable_path(feature.feature_id) }
    end
  end
end
