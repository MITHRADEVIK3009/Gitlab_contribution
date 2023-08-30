# frozen_string_literal: true

module Gitlab
  module Ci
    module Matching
      class BuildMatcher
        ATTRIBUTES = %i[
          protected
          tag_list
          build_ids
          project
          runner_allowlist
          runner_denylist
        ].freeze

        attr_reader(*ATTRIBUTES)
        alias_method :protected?, :protected

        def initialize(params)
          ATTRIBUTES.each do |attribute|
            instance_variable_set("@#{attribute}", params.fetch(attribute))
          end
        end

        def has_tags?
          tag_list.present?
        end

        def has_runner_allowlist?
          runner_allowlist.present?
        end

        def has_runner_denylist?
          runner_denylist.present?
        end
      end
    end
  end
end
