# frozen_string_literal: true

module Resolvers
  class RelatedMergeRequestsResolver < BaseResolver
    type ::Types::MergeRequestType.connection_type, null: true

    def resolve
      # rubocop: disable CodeReuse/ActiveRecord
      MergeRequest.where(
        id: ::Issues::ReferencedMergeRequestsService.new(project: object.project, current_user: current_user)
          .execute(object)
          .first
          .map(&:id)
      )
      # rubocop: enable CodeReuse/ActiveRecord
    end
  end
end
