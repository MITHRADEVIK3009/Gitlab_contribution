# frozen_string_literal: true

module Profile
  class BetaProgramEntity < Grape::Entity
    expose(:enabled) { |user| user.user_preference.enabled_beta_participation }
    expose(:beta_program_features, as: :features, using: ::Profile::BetaProgram::FeatureEntity)
  end
end
