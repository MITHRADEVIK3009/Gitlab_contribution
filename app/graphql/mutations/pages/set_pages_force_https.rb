# frozen_string_literal: true

module Mutations
  module Pages
    class SetPagesForceHttps < Base
      graphql_name 'SetPagesForceHttps'

      argument :value,
        GraphQL::Types::Boolean,
        required: true,
        description: "Indicates if user want to enforce https for their pages."

      authorize :admin_project

      def resolve(project_path:, value:)
        project = authorized_find!(project_path)

        project.set_pages_force_https(value)

        {
          project: project,
          errors: errors_on_object(project)
        }
      end
    end
  end
end
