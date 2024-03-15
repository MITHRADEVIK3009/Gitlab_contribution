# frozen_string_literal: true

module UserPreferences
  module BetaProgram
    class DisableService < BaseService
      def initialize(user)
        @preferences = user.user_preference
      end

      def execute
        preferences.update!(enabled_beta_participation: false)
        # TODO: disable all related features
      end

      private

      attr_reader :preferences
    end
  end
end
