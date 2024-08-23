# frozen_string_literal: true

# Conan Project-Level Package Manager Client API
module API
  module Conan
    module V2
      class ProjectPackages < ::API::Base
        feature_category :package_registry

        helpers ::API::Helpers::PackagesManagerClientsHelpers
        helpers ::API::Helpers::Packages::Conan::ApiHelpers
        helpers ::API::Helpers::RelatedResourcesHelpers

        helpers { def search_project = project }

        params do
          requires :id, types: [String, Integer], desc: 'The ID or URL-encoded path of the project'
        end

        resource :projects, requirements: API::NAMESPACE_OR_PROJECT_REQUIREMENTS do
          namespace ':id/packages/conan/v2' do
            params do
              requires :package_name, type: String,
                regexp: ::API::Concerns::Packages::ConanEndpoints::PACKAGE_COMPONENT_REGEX,
                desc: 'Package name', documentation: { example: 'my-package' }
              requires :package_version, type: String,
                regexp: ::API::Concerns::Packages::ConanEndpoints::PACKAGE_COMPONENT_REGEX,
                desc: 'Package version', documentation: { example: '1.0' }
              requires :package_username, type: String,
                regexp: ::API::Concerns::Packages::ConanEndpoints::CONAN_REVISION_USER_CHANNEL_REGEX,
                desc: 'Package username', documentation: { example: 'my-group+my-project' }
              requires :package_channel, type: String,
                regexp: ::API::Concerns::Packages::ConanEndpoints::CONAN_REVISION_USER_CHANNEL_REGEX,
                desc: 'Package channel', documentation: { example: 'stable' }
            end

            namespace 'conans/:package_name/:package_version/:package_username/:package_channel',
              requirements: ::API::Concerns::Packages::ConanEndpoints::PACKAGE_REQUIREMENTS do
              after_validation { check_username_channel }

              params do
                requires :recipe_revision, type: String, desc: 'Recipe revision',
                  documentation: { example: 'df28fd816be3a119de5ce4d374436b25' }
              end

              namespace 'revisions/:recipe_revision' do
                namespace 'packages/:conan_package_reference/revisions/:package_revision' do
                  desc 'Download package files metadata', detail: 'Introduced in GitLab 17.4',
                    success: 200, tags: %w[conan_packages]
                  namespace 'files' do
                    get(urgency: :low) do
                      not_found! unless package
                      package_files_metadata
                    end

                    namespace ':file_name',
                      requirements: ::API::Concerns::Packages::ConanEndpoints::FILE_NAME_REQUIREMENTS do
                      before { authenticate_non_get! }

                      desc 'Download package files', detail: 'Introduced in GitLab 17.4',
                        success: 200, tags: %w[conan_packages]
                      route_setting :authentication, job_token_allowed: true, basic_auth_personal_access_token: true
                      get(urgency: :low) { download_package_file(:package_file) }

                      desc 'Workhorse authorize the conan package file', detail: 'Introduced in GitLab 12.6',
                        success: 200, tags: %w[conan_packages]
                      route_setting :authentication, job_token_allowed: true, basic_auth_personal_access_token: true
                      put 'authorize', urgency: :low do
                        authorize_workhorse!(subject: project, maximum_size: project.actual_limits.conan_max_file_size)
                      end

                      desc 'Upload package files', detail: 'Introduced in GitLab 12.6',
                        success: 200, tags: %w[conan_packages]
                      params do
                        requires :file, type: ::API::Validations::Types::WorkhorseFile,
                          desc: 'The package file to be published', documentation: { type: 'file' }
                      end
                      route_setting :authentication, job_token_allowed: true, basic_auth_personal_access_token: true
                      put(urgency: :low) { upload_package_file(:package_file) }
                    end
                  end
                end

                namespace 'files' do
                  desc 'Download recipe files metadata', detail: 'Introduced in GitLab 17.4',
                    success: 200, tags: %w[conan_packages]
                  get(urgency: :low) do
                    not_found! unless package
                    recipe_files_metadata
                  end

                  params do
                    requires :file_name, type: String, desc: 'Package file name',
                      values: ::API::Concerns::Packages::ConanEndpoints::CONAN_FILES,
                      documentation: { example: 'conanfile.py' }
                  end

                  namespace ':file_name',
                    requirements: ::API::Concerns::Packages::ConanEndpoints::FILE_NAME_REQUIREMENTS do
                    before { authenticate_non_get! }

                    desc 'Download recipe files', detail: 'Introduced in GitLab 17.4',
                      success: 200, tags: %w[conan_packages]
                    route_setting :authentication, job_token_allowed: true, basic_auth_personal_access_token: true
                    get(urgency: :low) { download_package_file(:recipe_file) }

                    desc 'Upload recipe package files', detail: 'Introduced in GitLab 12.6',
                      success: 200, tags: %w[conan_packages]
                    params do
                      requires :file, type: ::API::Validations::Types::WorkhorseFile,
                        desc: 'The package file to be published', documentation: { type: 'file' }
                    end
                    route_setting :authentication, job_token_allowed: true, basic_auth_personal_access_token: true
                    put(urgency: :low) { upload_package_file(:recipe_file) }

                    desc 'Workhorse authorize the conan recipe file', detail: 'Introduced in GitLab 12.6',
                      success: 200, tags: %w[conan_packages]
                    route_setting :authentication, job_token_allowed: true, basic_auth_personal_access_token: true
                    put 'authorize', urgency: :low do
                      authorize_workhorse!(subject: project, maximum_size: project.actual_limits.conan_max_file_size)
                    end
                  end
                end
              end
            end

            include ::API::Concerns::Packages::ConanEndpoints
          end
        end
      end
    end
  end
end
