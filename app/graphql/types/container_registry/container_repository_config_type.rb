# frozen_string_literal: true

module Types
  module ContainerRegistry
    class ContainerRepositoryConfigType < Types::BaseObject
      graphql_name 'ContainerRepositoryConfigType'
      include Gitlab::Graphql::Authorize::AuthorizeResource

      description 'Details of a container repository\'s specific image'
      authorize :read_container_image

      field :architecture, GraphQL::Types::String,
        null: false,
        description: 'Target architecture of the image.'

      field :digest, GraphQL::Types::String,
        null: false,
        description: 'Unique content-addressable identifier of the image.'

      field :media_type, GraphQL::Types::String,
        null: false,
        description: 'Media type of the image configuration.'

      field :os, GraphQL::Types::String,
        null: false,
        description: 'Target operating system of the image.'
    end
  end
end
