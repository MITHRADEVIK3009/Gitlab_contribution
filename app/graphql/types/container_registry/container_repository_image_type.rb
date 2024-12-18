# frozen_string_literal: true

module Types
  module ContainerRegistry
    class ContainerRepositoryImageType < Types::BaseObject
      graphql_name 'ContainerRepositoryImageType'
      include Gitlab::Graphql::Authorize::AuthorizeResource

      description 'Details of a container repository\'s specific image'
      authorize :read_container_image

      field :config, Types::ContainerRegistry::ContainerRepositoryConfigtype,
        null: true,
        description: 'Configuration details of the container image.'

      field :manifest, Types::ContainerRegistry::ContainerRepositoryImageManifestType,
        null: false,
        description: 'Manifest information of the container image.'

      field :size_bytes, GraphQL::Types::Int,
        null: false,
        description: 'Size of the image in bytes.'
    end
  end
end
