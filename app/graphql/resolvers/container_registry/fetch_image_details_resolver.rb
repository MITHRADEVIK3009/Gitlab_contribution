# frozen_string_literal: true

module Resolvers
  module ContainerRegistry
    class FetchImageDetailsResolver < BaseResolver
      include Gitlab::Graphql::Authorize::AuthorizeResource

      authorize :read_container_image

      type Types::ContainerRegistry::ContainerRepositoryFetchDetailsByTag, null: true
      argument :image_name, GraphQL::Types::String, required: true,
        description: 'Name of the image tag to fetch details for.'
      argument :repository, GraphQL::Types::String, required: true,
        description: 'Full path of the container repository.'

      def resolve(repository:, image_name:)
        # Authorize the user
        # Fetch the tag details
        tag_details = fetch_tag_details(repository, image_name)
        # Return nil if tag details couldn't be fetched

        return if tag_details.nil?

        # Transform the API response to match our GraphQL type
        {
          repository: tag_details['repository'],
          name: tag_details['name'],
          created_at: tag_details['created_at'],
          updated_at: tag_details['updated_at'],
          published_at: tag_details['published_at'],
          image: {
            size_bytes: tag_details['image']['size_bytes'],
            manifest: tag_details['image']['manifest'],
            config: tag_details['image']['config']
          }
        }
      end

      private

      def fetch_tag_details(repository, image_name)
        ContainerRegistry::GitlabApiClient.container_repository_fetch_details_by_tag(repository, image_name)
      end
    end
  end
end
