# frozen_string_literal: true

module Resolvers
  # rubocop:disable Gitlab/BoundedContexts -- This type is used by multiple contexts
  class PagesDomainsResolver < BaseResolver
    type Types::PagesDomainType.connection_type, null: true

    argument :sort, Types::SortEnum, required: false, description: "Sort results."

    def resolve(**args)
      Pages::DomainsFinder.new(object, args).execute
    end
  end
  # rubocop:enable Gitlab/BoundedContexts
end
