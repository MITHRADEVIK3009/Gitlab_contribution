# frozen_string_literal: true

module Types
  module Pages
    class CertificateValidityType < Types::BaseObject
      graphql_name 'PagesDomainCertificateValidity'
      description 'Validity period information for a Pages domain certificate'

      authorize :read_pages_domain

      field :after, GraphQL::Types::ISO8601DateTime, null: true,
        description: 'Date and time when the certificate validity ends.'
      field :before, GraphQL::Types::ISO8601DateTime, null: true,
        description: 'Date and time when the certificate validity begins.'
    end
  end
end
