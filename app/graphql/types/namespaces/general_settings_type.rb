# frozen_string_literal: true

module Types
  module Namespaces
    class GeneralSettingsType < BaseObject
      graphql_name 'GeneralSettings'
      description 'General settings for the namespace'

      authorize :admin_group

      field :step_up_auth_required_oauth_provider,
        GraphQL::Types::String,
        null: true,
        description: 'OAuth provider required for step-up authentication.'

      def step_up_auth_required_oauth_provider
        return unless Feature.enabled?(:omniauth_step_up_auth_for_namespace, object)

        object.step_up_auth_required_oauth_provider
      end
    end
  end
end
