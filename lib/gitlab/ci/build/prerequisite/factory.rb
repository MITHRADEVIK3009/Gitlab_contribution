# frozen_string_literal: true

module Gitlab
  module Ci
    module Build
      module Prerequisite
        class Factory
          include Gitlab::Utils::StrongMemoize

          attr_reader :build

          def self.prerequisites
            [KubernetesNamespace, ManagedResource, AdmissionValidation]
          end

          def initialize(build)
            @build = build
          end

          def unmet
            build_prerequisites.select(&:unmet?)
          end

          def all
            build_prerequisites
          end

          private

          def build_prerequisites
            # we're calling this more now, so we should avoid
            # the penalty of constantly re-allocating new objects
            self.class.prerequisites.map do |prerequisite|
              prerequisite.new(build)
            end
          end
          strong_memoize_attr :build_prerequisites
        end
      end
    end
  end
end
