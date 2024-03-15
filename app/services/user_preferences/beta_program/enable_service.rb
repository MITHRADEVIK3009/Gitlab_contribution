# frozen_string_literal: true

module UserPreferences
  module BetaProgram
    class EnableService < BaseService
      def initialize(user)
        @preferences = user.user_preference
      end

      def execute
        preferences.update!(enabled_beta_participation: true)
        # TODO: remove user from Beta group? marketing disable?
      end

      private

      attr_reader :preferences
    end
  end
end
