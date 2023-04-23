module Resolvers
    class DependencyProxyManifestResolver < BaseResolver
        type Types::DependencyProxy::ManifestType.connection_type, null: true

        argument :file_name, GraphQL::Types::String,
                 required: false,
                 description: 'Search by manifest name'

        argument :sort, Types::DependencyProxyManifestSortEnum,
                required: false

        def resolve(**filters)
            search_str = filters[:file_name]
            sort_arg = filters[:sort] || 'NAME_ASC'
            object.dependency_proxy_manifests.filter_by_name(search_str).order_by(sort_arg)
        end
    end
end
