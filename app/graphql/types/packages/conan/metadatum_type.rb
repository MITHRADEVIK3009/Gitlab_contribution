# frozen_string_literal: true

module Types
  module Packages
    module Conan
      class MetadatumType < BaseObject
        graphql_name 'ConanMetadata'
        description 'Conan metadata'

        authorize :read_package

        field :architecture, GraphQL::Types::String, null: true, description: 'Architecture of the package.'
        field :build_type, GraphQL::Types::String, null: true, description: 'Build type of the package.'
        field :compiler, GraphQL::Types::String, null: true, description: 'Compiler used for the package.'
        field :compiler_cppstd, GraphQL::Types::String, null: true, description: 'C++ standard used by the compiler.'
        field :compiler_libcxx, GraphQL::Types::String, null: true,
          description: 'C++ standard library used by the compiler.'
        field :compiler_version, GraphQL::Types::String, null: true, description: 'Version of the compiler used.'
        field :created_at, Types::TimeType, null: false, description: 'Date of creation.'
        field :id, ::Types::GlobalIDType[::Packages::Conan::Metadatum], null: false, description: 'ID of the metadatum.'
        field :os, GraphQL::Types::String, null: true, description: 'Operating system for the package.'
        field :package_channel, GraphQL::Types::String, null: false, description: 'Channel of the Conan package.'
        field :package_username, GraphQL::Types::String, null: false, description: 'Username of the Conan package.'
        field :recipe, GraphQL::Types::String, null: false, description: 'Recipe of the Conan package.'
        field :recipe_path, GraphQL::Types::String, null: false, description: 'Recipe path of the Conan package.'
        field :updated_at, Types::TimeType, null: false, description: 'Date of most recent update.'
      end
    end
  end
end
