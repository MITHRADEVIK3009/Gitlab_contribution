# frozen_string_literal: true

module Resolvers
  class PagesDomainsResolver < BaseResolver
    type Types::PagesDomainType.connection_type, null: true

    argument :sort, Types::SortEnum, required: false, description: "Sort results."

    def resolve(**args)
      Pages::DomainsFinder.new(object, args).execute
    end
  end
end
