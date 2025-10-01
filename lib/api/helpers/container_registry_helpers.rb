# frozen_string_literal: true

module API
  module Helpers
    module ContainerRegistryHelpers
      extend ActiveSupport::Concern

      included do
        rescue_from Faraday::Error, ::ContainerRegistry::Path::InvalidRegistryPathError do |e|
          service_unavailable!('We are having trouble connecting to the container registry. If this error persists, please review the troubleshooting documentation.')
        end
      end

      def self.sort_options
        %w[name published_at created_at updated_at]
      end

      def self.sort_options_help
        sort_options.map { |option| "`#{option}`" }.to_sentence(last_word_connector: ' or ')
      end
    end
  end
end
