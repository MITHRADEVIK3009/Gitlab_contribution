# frozen_string_literal: true

module Types
  module ContainerRegistry
    class ContainerRepositoryManifestType < Types::BaseObject
      graphql_name 'ContainerRepositoryImageManifestType'
      include Gitlab::Graphql::Authorize::AuthorizeResource

      description 'Details of a container repository\'s specific image'
      authorize :read_container_image

      field :digest, GraphQL::Types::String,
        null: false,
        description: 'Digest of the image manifest.'

      field :media_type, GraphQL::Types::String,
        null: false,
        description: 'Media type of the image manifest.'

      field :references, [Types::ContainerRegistry::ContainerRepositoryManifestType],
        null: true,
        description: 'List of manifests referenced by the image index.'
    end
  end
end
