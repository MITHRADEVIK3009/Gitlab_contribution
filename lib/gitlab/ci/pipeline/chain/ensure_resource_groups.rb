# frozen_string_literal: true

module Gitlab
  module Ci
    module Pipeline
      module Chain
        class EnsureResourceGroups < Chain::Base
          def perform!
            pipeline.stages.map(&:statuses).flatten.each(&method(:ensure_resource_group))
          end

          def break?
            false
          end

          private

          def ensure_resource_group(processable)
            # raise "Job options: #{processable.options}"

            return unless processable.is_a?(::Ci::Processable)

            value = processable.options.delete(:resource_group)

            resource_group = ::Gitlab::Ci::Pipeline::Seed::Processable::ResourceGroup
              .new(processable, value).to_resource

            processable.resource_group = resource_group
          end
        end
      end
    end
  end
end
