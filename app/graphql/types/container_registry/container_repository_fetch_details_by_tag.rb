# frozen_string_literal: true

module Types
  module ContainerRegistry
    class ContainerRepositoryFetchDetailsByTag < Types::BaseObject
      graphql_name 'ContainerRepositoryFetchDetailsByTag'
      include Gitlab::Graphql::Authorize::AuthorizeResource

      description 'Details of a container repository\'s specific image'
      authorize :read_container_image

      field :image, Types::ContainerRegistry::ContainerRepositoryImageType,
        null: false,
        description: 'Details of the container image.'

      field :name, GraphQL::Types::String,
        null: false,
        description: 'Name of the image or tag.'

      field :published_at, GraphQL::Types::ISO8601DateTime,
        null: false,
        description: 'Timestamp when the image tag was last published.'

      field :repository, GraphQL::Types::String,
        null: false,
        description: 'Path of the container repository.'

      field :updated_at, GraphQL::Types::ISO8601DateTime,
        null: true,
        description: 'Timestamp when the image tag was last updated.'
    end
  end
end
