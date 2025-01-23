# frozen_string_literal: true

module Mutations
  module Pages
    class SetPagesUseUniqueDomain < Base
      graphql_name 'SetPagesUseUniqueDomain'

      argument :id,
        ::Types::GlobalIDType[Project],
        null: false,
        description: "Indicates the id of the project."

      argument :value,
        GraphQL::Types::Boolean,
        null: false,
        description: "Indicates if user want to use unique subdomain for their pages."

      field :project,
        GraphQL::Types::Project,
        null: false,
        description: "All information of the project."

      authorize :admin_project

      def resolve(id:, value:)
        project = authorized_find!(id)

        project.set_pages_use_unique_domain(value)

        {
          project: project,
          errors: errors_on_object(project)
        }
      end
    end
  end
end
