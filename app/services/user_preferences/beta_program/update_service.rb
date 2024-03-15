# frozen_string_literal: true

module UserPreferences
  module BetaProgram
    class UpdateService < BaseService
      def initialize(user)
        @preferences = user.user_preference
      end

      def execute(features)
        # TODO: enable user-related features list
      end

      private

      attr_reader :preferences
    end
  end
end
