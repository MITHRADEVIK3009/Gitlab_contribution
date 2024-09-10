# frozen_string_literal: true

# Conan Project-Level Package Manager Client API
module API
  module Conan
    module V2
      class ProjectPackages < ::API::Base
        after_validation do
          if Feature.disabled?(:conan_package_revisions_support, project)
            render_api_error!("'conan_package_revisions_support' feature flag is disabled", :not_found)
          end
        end

        feature_category :package_registry

        helpers do
          def search_project
            project
          end
        end

        params do
          requires :id, types: [String, Integer], desc: 'The ID or URL-encoded path of the project'
        end

        resource :projects, requirements: API::NAMESPACE_OR_PROJECT_REQUIREMENTS do
          namespace ':id/packages/conan/v2' do
            namespace "conans/:package_name/:package_version/:package_username/:package_channel" do
              params do
                requires :recipe_revision, type: String, desc: 'Recipe revision',
                  documentation: { example: 'df28fd816be3a119de5ce4d374436b25' }
                requires :file_name, type: String, desc: 'Package file name',
                  values: ::API::Concerns::Packages::ConanEndpoints::CONAN_FILES,
                  documentation: { example: 'conanfile.py' }
              end

              route_setting :authentication, job_token_allowed: true, basic_auth_personal_access_token: true
              desc 'Download package files' do
                detail 'This feature was introduced in GitLab 17.4'
                success code: 200
                failure [
                  { code: 401, message: 'Unauthorized' },
                  { code: 404, message: 'Not Found' }
                ]
                tags %w[conan_packages]
              end
              get 'revisions/:recipe_revision/files/:filename', urgency: :low do
                not_found!
              end
            end
            include ::API::Concerns::Packages::ConanEndpoints
          end
        end
      end
    end
  end
end
