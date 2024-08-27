# frozen_string_literal: true

module Types
  module Repository
    # rubocop: disable Graphql/AuthorizeTypes -- some reason
    # This is presented through `Repository` that has its own authorization
    class TagType < BaseObject
      graphql_name 'RepositoryTag'
      include Gitlab::Utils::StrongMemoize

      description 'Tag of a repository'

      field :id, GraphQL::Types::ID, null: false, calls_gitaly: true,
        description: 'ID of the tag.'

      field :message, GraphQL::Types::String, null: true, description: 'Message of the tag.'
      field :name, GraphQL::Types::String, null: true, description: 'Name of the tag.'
      field :target, GraphQL::Types::String, null: true, description: 'Target of the tag.'

      def repository
        object.repository
      end
    end
    # rubocop: enable Graphql/AuthorizeTypes
  end
end
