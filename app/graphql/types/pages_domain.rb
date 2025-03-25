# frozen_string_literal: true

module Types
  class PagesDomain < BaseObject # rubocop:disable Gitlab/BoundedContexts
    graphql_name 'PagesDomain'
    description 'Represents a pages domain.'
    authorize :read_pages_domains

    field :auto_ssl_enabled, GraphQL::Types::Boolean, null: true,
      description: 'Whether auto SSL is enabled for the domain.'
    field :auto_ssl_failed, GraphQL::Types::Boolean, null: true, # rubocop:disable GraphQL/ExtractType
      description: 'Whether auto ssl failed.'
    field :certificate, GraphQL::Types::String, null: true,
      description: 'Certificate for the domain.'
    field :certificate_source, Types::CertificateSourceEnum, null: true,
      description: 'Source of the certificate.'
    field :certificate_valid_not_after, null: true,
      description: 'Expiration date of the certificate.'
    field :certificate_valid_not_before, GraphQL::Types::ISO8601DateTime, null: true, # rubocop:disable GraphQL/ExtractType
      description: 'Starting time the certificate is valid for the domain.'
    field :domain, GraphQL::Types::String, null: true,
      description: 'Domain name.'
    field :enable_util, GraphQL::Types::ISO8601DateTime, null: true,
      description: 'Time the domain was enabled.'
    field :id, GraphQL::Types::ID, null: false,
      description: 'ID of the Pages Domain.'
    field :remove_at, GraphQL::Types::ISO8601DateTime, null: true,
      description: 'Time the domain will be removed.'
    field :verified_at, GraphQL::Types::ISO8601DateTime, null: true,
      description: 'Time the domain was verified.'
    field :wildcard, GraphQL::Types::Boolean, null: true,
      description: 'Whether the domain is a wildcard domain.'
  end
end
