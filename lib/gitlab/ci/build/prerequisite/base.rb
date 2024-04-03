# frozen_string_literal: true

module Gitlab
  module Ci
    module Build
      module Prerequisite
        class Base
          include Utils::StrongMemoize

          attr_reader :build
          delegate :name, to: :class

          def initialize(build)
            @build = build
            @name = self.class.name
          end

          def unmet?
            raise NotImplementedError
          end

          def complete!
            satisfy_prerequisite
          end

          def satisfy_prerequisite
            raise NotImplementedError
          end
        end
      end
    end
  end
end
