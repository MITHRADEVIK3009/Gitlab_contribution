# frozen_string_literal: true

module Profiles
  module BetaProgram
    class FeaturesController < ::Profiles::ApplicationController
      def enable
        return head(:not_found) if feature.nil?

        feature.update!(enabled: true)
      end

      def disable
        return head(:not_found) if feature.nil?

        feature.update!(enabled: false)
      end

      private

      def feature
        @feature ||=
          ::BetaProgram::FeaturesFinder.new.find_for(current_user)
            .find { |feature| feature.feature_id == params[:feature_id] }
      end
    end
  end
end
