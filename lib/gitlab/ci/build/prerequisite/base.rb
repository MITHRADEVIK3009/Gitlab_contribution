# frozen_string_literal: true

module Gitlab
  module Ci
    module Build
      module Prerequisite
        class Base
          include Utils::StrongMemoize

          attr_reader :build, :name

          def initialize(build)
            @build = build
            @name = self.class.name
          end

          def unmet?
            raise NotImplementedError
          end

          def complete!
            satisfy_prerequisite
            # Non exceptional transition attempt
            # Do we want this to raise an exception at some point
            # if prereqs are not met?
            build.enqueue_preparing
          end

          def satisfy_prerequisite
            raise NotImplementedError
          end
        end
      end
    end
  end
end
