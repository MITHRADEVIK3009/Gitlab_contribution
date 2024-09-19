# frozen_string_literal: true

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

        resource :projects, requirements: API::NAMESPACE_OR_PROJECT_REQUIREMENTS do
          namespace ':id/packages/conan/v2' do
            namespace "conans/:package_name/:package_version/:package_username/:package_channel" do
              after_validation do
                check_username_channel
              end

              desc 'Download package files' do
                detail 'This feature was introduced in GitLab 17.5'
                success code: 200
                failure [
                  { code: 401, message: 'Unauthorized' },
                  { code: 404, message: 'Not Found' }
                ]
                tags %w[conan_packages]
                hidden true
              end

              params do
                requires :recipe_revision, type: String,
                  regexp: ::API::Concerns::Packages::Conan::ConanEndpoints::CONAN_REVISION_REGEX,
                  desc: 'Recipe revision', documentation: { example: 'df28fd816be3a119de5ce4d374436b25' }
                requires :file_name, type: String,
                  regexp: ::API::Concerns::Packages::Conan::ConanEndpoints::FILE_NAME_REQUIREMENTS,
                  desc: 'Package file name', values: ::API::Concerns::Packages::Conan::ConanEndpoints::CONAN_FILES,
                  documentation: { example: 'conanfile.py' }
                requires :package_name, type: String,
                  regexp: ::API::Concerns::Packages::Conan::ConanEndpoints::PACKAGE_COMPONENT_REGEX,
                  desc: 'Package name', documentation: { example: 'my-package' }
                requires :package_version, type: String,
                  regexp: ::API::Concerns::Packages::Conan::ConanEndpoints::PACKAGE_COMPONENT_REGEX,
                  desc: 'Package version', documentation: { example: '1.0' }
                requires :package_username, type: String,
                  regexp: ::API::Concerns::Packages::Conan::ConanEndpoints::CONAN_REVISION_USER_CHANNEL_REGEX,
                  desc: 'Package username', documentation: { example: 'my-group+my-project' }
                requires :package_channel, type: String,
                  regexp: ::API::Concerns::Packages::Conan::ConanEndpoints::CONAN_REVISION_USER_CHANNEL_REGEX,
                  desc: 'Package channel', documentation: { example: 'stable' }
              end

              route_setting :authentication, job_token_allowed: true, basic_auth_personal_access_token: true

              get 'revisions/:recipe_revision/files/:filename', urgency: :low do
                :not_found!
              end
            end
            include ::API::Concerns::Packages::Conan::ConanEndpoints
          end
        end
      end
    end
  end
end
