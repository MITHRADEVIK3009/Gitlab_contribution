# frozen_string_literal: true

module Resolvers
  module Ci
    class RunnerAssociatedProjectsResolver < RunnerProjectsResolver
      type Types::ProjectType.connection_type, null: true

      def resolve_with_lookahead(**args)
        super(**args.merge(exclude_owner_project: true))
      end
    end
  end
end
