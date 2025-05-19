# frozen_string_literal: true

module Types
  module Pages
    class PagesDomainType < Types::BaseObject
      graphql_name 'PagesDomain'
      description 'Represents a Pages domain.'

      authorize :read_pages_domain

<<<<<<< HEAD
      # rubocop:disable GraphQL/ExtractType -- Keeping these fields in PagesDomain to match REST API as requested in MR feedback
      field :auto_ssl_enabled, GraphQL::Types::Boolean, null: true,
        description: 'Whether AutoSSL is enabled for the domain.'
      field :auto_ssl_failed, GraphQL::Types::Boolean, null: true,
        description: 'Whether AutoSSL failed.'
      # rubocop:enable GraphQL/ExtractType

=======
      field :auto_ssl, Types::Pages::AutoSslType, null: true,
        description: 'Auto SSL configuration for the domain.'
>>>>>>> 4a3bc65ac4d6 (Implement PagesDomain GraphQL types with nested structure)
      field :certificate, Types::Pages::CertificateType, null: true,
        description: 'Certificate information for the domain.'
      field :domain, GraphQL::Types::String, null: true,
        description: 'Domain name.'
      field :enabled_until, GraphQL::Types::ISO8601DateTime, null: true,
        description: 'Time until the domain is enabled.'
      field :id, GraphQL::Types::ID, null: false,
        description: 'ID of the Pages domain.'
      field :remove_at, GraphQL::Types::ISO8601DateTime, null: true,
        description: 'Time the domain will be removed.'
      field :verified_at, GraphQL::Types::ISO8601DateTime, null: true,
        description: 'Time the domain was verified.'
      field :wildcard, GraphQL::Types::Boolean, null: true,
        description: 'Whether the domain is a wildcard.'

<<<<<<< HEAD
=======
      def auto_ssl
        {
          enabled: object.auto_ssl_enabled,
          failed: object.auto_ssl_failed
        }
      end

>>>>>>> 4a3bc65ac4d6 (Implement PagesDomain GraphQL types with nested structure)
      def certificate
        return unless object.certificate.present?

        {
          certificate: object.certificate,
          source: object.certificate_source,
          valid_not_after: object.certificate_valid_not_after,
          valid_not_before: object.certificate_valid_not_before
        }
      end
    end
  end
end
