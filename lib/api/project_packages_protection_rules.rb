# frozen_string_literal: true

module API
  class ProjectPackagesProtectionRules < ::API::Base
    feature_category :package_registry

    before do
      authenticate!
    end

    params do
      requires :id, types: [String, Integer], desc: 'The ID or URL-encoded path of the project'
    end
    resource :projects, requirements: API::NAMESPACE_OR_PROJECT_REQUIREMENTS do
      desc 'Get the list of project fetch statistics for the last 30 days' do
        success Entities::Projects::Packages::Protection::Rule
        failure [
          { code: 404, message: '404 Project Not Found' },
          { code: 401, message: '401 Unauthorized' }
        ]
        tags %w[projects]
      end

      get ":id/packages/protection/rules" do
        authorize_admin_project

        project = find_project(params[:id])

        present project.package_protection_rules, with: Entities::Projects::Packages::Protection::Rule
      end
    end
  end
end
