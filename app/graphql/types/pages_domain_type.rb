# frozen_string_literal: true

module Types
  class PagesDomainType < BaseObject
    graphql_name 'PagesDomain'
    description 'Represents a pages domain'

    connection_type_class Types::CountableConnectionType

    field :id, GraphQL::Types::ID, null: false,
      description: 'ID of the Pages Domain.'
    field :domain, GraphQL::Types::String, null: true,
      description: 'Domain name.'
    field :certificate, GraphQL::Types::String, null: true,
      description: 'Certificate for the domain.'
    field :verified_at, GraphQL::Types::ISO8601DateTime, null: true,
      description: 'Time the domain was verified.'
    field :enabled_until, GraphQL::Types::ISO8601DateTime, null: true,
      description: 'Time until the domain is enabled.'
    field :remove_at, GraphQL::Types::ISO8601DateTime, null: true,
      description: 'Time the domain will be removed.'
    field :auto_ssl_enabled, GraphQL::Types::Boolean, null: true,
      description: 'Whether ssl is enabled for the domain.'
    field :certificate_valid_not_before, GraphQL::Types::ISO8601DateTime, null: true,
      description: 'Starting time the certificate is valid for the domain.'
    field :certificate_valid_not_after, GraphQL::Types::ISO8601DateTime, null: true,
      description: 'Expiration time of the certificate for the domain.'
    field :certificate_source, Types::CertificateSourceEnum, null: true,
      description: 'Source of the certificate.'
    field :wildcard, GraphQL::Types::Boolean, null: true,
      description: 'Whether the domain is a wildcard.'
    field :auto_ssl_failed, GraphQL::Types::Boolean, null: true,
      description: 'Whether auto ssl failed'

    def project
      ::Project.find(object.project_id)
    end
  end
end
