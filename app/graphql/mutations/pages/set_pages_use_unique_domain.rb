# frozen_string_literal: true

module Mutations
  module Pages
    class SetPagesUseUniqueDomain < Base
      graphql_name 'SetPagesUseUniqueDomain'

      argument :value,
        GraphQL::Types::Boolean,
        required: true,
        description: "Indicates if user want to use unique subdomain for their pages."

      authorize :admin_project

      def resolve(project_path:, value:)
        project = authorized_find!(project_path)

        project.set_pages_use_unique_domain(value)

        {
          project: project,
          errors: errors_on_object(project)
        }
      end
    end
  end
end
