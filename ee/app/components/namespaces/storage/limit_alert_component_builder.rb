# frozen_string_literal: true

module Namespaces
  module Storage
    class LimitAlertComponentBuilder
      def self.build(context:, user:)
        if Enforcement.enforce_limit?(context.root_ancestor)
          LimitAlertComponent.new(context: context,
            user: user,
            repository_size_excess_project: context.root_ancestor.repository_size_excess_project)

        else
          RepositoryLimitAlertComponent.new(context: context,
            user: user,
            repository_size_excess_project: context.root_ancestor.repository_size_excess_project)
        end
      end
    end
  end
end
