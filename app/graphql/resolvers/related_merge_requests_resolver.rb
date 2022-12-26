# frozen_string_literal: true

module Resolvers
  class RelatedMergeRequestsResolver < BaseResolver
    type ::Types::MergeRequestType.connection_type, null: true

    def resolve
      ::Issues::ReferencedMergeRequestsService.new(project: object.project, current_user: current_user)
          .execute(object)
          .first
    end
  end
end
