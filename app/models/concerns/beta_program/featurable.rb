# frozen_string_literal: true

module BetaProgram
  module Featurable
    extend ActiveSupport::Concern

    def beta_program_features
      ::BetaProgram::FeaturesFinder.new.find_for(self)
    end
  end
end
