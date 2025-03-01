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

      feature_flag_names = @description.to_s.scan(FEATURE_FLAG_CREATION_REGEX).flatten

      truncated_names = feature_flag_names.map do |name|
        name.length > 63 ? name[0..62] : name
      end

      truncated_names.uniq
    end
  end
end
