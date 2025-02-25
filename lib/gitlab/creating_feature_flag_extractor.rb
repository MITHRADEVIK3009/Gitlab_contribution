# frozen_string_literal: true

module Gitlab
  class CreatingFeatureFlagExtractor
    FEATURE_FLAG_CREATION_REGEX = begin
      pattern = Gitlab.config.gitlab.feature_flag_creation_pattern
      Regexp.new(pattern).freeze
    end

    def initialize(description)
      @description = description
    end

    def extract_feature_flag_names
      return [] if @description.nil?

      closing_statements = []
      @description.to_s.scan(FEATURE_FLAG_CREATION_REGEX) do
        closing_statements << Regexp.last_match[0]
      end
    end
  end
end
