# frozen_string_literal: true

module Types
  module Pages
    class AutoSslType < Types::BaseObject
      graphql_name 'PagesDomainAutoSsl'
      description 'Auto SSL configuration for a Pages domain'

      authorize :read_pages_domain

      field :enabled, GraphQL::Types::Boolean, null: true,
        description: 'Whether SSL is enabled for the domain.'
      field :failed, GraphQL::Types::Boolean, null: true,
        description: 'Whether AutoSSL failed.'
    end
  end
end
