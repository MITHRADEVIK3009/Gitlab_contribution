# frozen_string_literal: true

module Types
  module Pages
    class CertificateType < Types::BaseObject
      graphql_name 'PagesDomainCertificate'
      description 'Certificate information for a Pages domain'

      authorize :read_pages_domain

      field :certificate, GraphQL::Types::String, null: true,
        description: 'Certificate for the domain.'
      field :source, Types::Pages::CertificateSourceEnum, null: true,
        description: 'Source of the certificate.'
      field :validity, Types::Pages::CertificateValidityType, null: true,
        description: 'Validity period of the certificate.'

      def validity
        {
          after: object[:valid_not_after],
          before: object[:valid_not_before]
        }
      end
    end
  end
end
