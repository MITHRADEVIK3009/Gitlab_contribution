# frozen_string_literal: true

# Conan Package Manager Client API
#
# These API endpoints are not consumed directly by users, so there is no documentation for the
# individual endpoints. They are called by the Conan package manager client when users run commands
# like `conan install` or `conan upload`. The usage of the GitLab Conan repository is documented here:
# https://docs.gitlab.com/ee/user/packages/conan_repository/#installing-a-package
#
# Technical debt: https://gitlab.com/gitlab-org/gitlab/issues/35798
module API
  module Concerns
    module Packages
      module ConanV2Endpoints
        extend ActiveSupport::Concern

        PACKAGE_REQUIREMENTS = {
          package_name: API::NO_SLASH_URL_PART_REGEX,
          package_version: API::NO_SLASH_URL_PART_REGEX,
          package_username: API::NO_SLASH_URL_PART_REGEX,
          package_channel: API::NO_SLASH_URL_PART_REGEX
        }.freeze

        FILE_NAME_REQUIREMENTS = {
          file_name: API::NO_SLASH_URL_PART_REGEX
        }.freeze

        PACKAGE_COMPONENT_REGEX = Gitlab::Regex.conan_recipe_component_regex
        CONAN_REVISION_REGEX = Gitlab::Regex.conan_revision_regex
        CONAN_REVISION_USER_CHANNEL_REGEX = Gitlab::Regex.conan_recipe_user_channel_regex
        CONAN_CAPABILITIES = %w(REVISIONS)

        CONAN_FILES = (Gitlab::Regex::Packages::CONAN_RECIPE_FILES + Gitlab::Regex::Packages::CONAN_PACKAGE_FILES).uniq.freeze

        included do
          feature_category :package_registry

          helpers ::API::Helpers::PackagesManagerClientsHelpers
          helpers ::API::Helpers::Packages::Conan::ApiHelpers
          helpers ::API::Helpers::RelatedResourcesHelpers

          rescue_from ActiveRecord::RecordInvalid do |e|
            render_api_error!(e.message, 400)
          end

          before do
            not_found! if Gitlab::FIPS.enabled?
            require_packages_enabled!

            # Personal access token will be extracted from Bearer or Basic authorization
            # in the overridden find_personal_access_token or find_user_from_job_token helpers
            authenticate_non_get!
          end

          desc 'Ping the Conan API' do
            detail 'This feature was introduced in GitLab 12.2'
            success code: 200
            failure [
              { code: 404, message: 'Not Found' }
            ]
            tags %w[conan_packages]
          end

          route_setting :authentication, job_token_allowed: true, basic_auth_personal_access_token: true

          get 'ping', urgency: :default do
            header 'X-Conan-Server-Capabilities', CONAN_CAPABILITIES.join(',')
          end

          desc 'Search for packages' do
            detail 'This feature was introduced in GitLab 12.4'
            success code: 200
            failure [
              { code: 404, message: 'Not Found' }
            ]
            tags %w[conan_packages]
          end

          params do
            requires :q, type: String, desc: 'Search query', documentation: { example: 'Hello*' }
          end

          route_setting :authentication, job_token_allowed: true, basic_auth_personal_access_token: true

          get 'conans/search', urgency: :low do
            service = ::Packages::Conan::SearchService.new(search_project, current_user, query: params[:q]).execute

            service.payload
          end

          namespace 'users' do
            before do
              authenticate!
            end

            format :txt
            content_type :txt, 'text/plain'

            desc 'Authenticate user against conan CLI' do
              detail 'This feature was introduced in GitLab 12.2'
              success code: 200
              failure [
                { code: 401, message: 'Unauthorized' },
                { code: 404, message: 'Not Found' }
              ]
              tags %w[conan_packages]
            end

            route_setting :authentication, job_token_allowed: true, basic_auth_personal_access_token: true

            get 'authenticate', urgency: :low do
              unauthorized! unless token

              token.to_jwt
            end

            desc 'Check for valid user credentials per conan CLI' do
              detail 'This feature was introduced in GitLab 12.4'
              success code: 200
              failure [
                { code: 401, message: 'Unauthorized' },
                { code: 404, message: 'Not Found' }
              ]
              tags %w[conan_packages]
            end

            route_setting :authentication, job_token_allowed: true, basic_auth_personal_access_token: true

            get 'check_credentials', urgency: :default do
              authenticate!
              :ok
            end
          end

          params do
            requires :package_name, type: String, regexp: PACKAGE_COMPONENT_REGEX, desc: 'Package name', documentation: { example: 'my-package' }
            requires :package_version, type: String, regexp: PACKAGE_COMPONENT_REGEX, desc: 'Package version', documentation: { example: '1.0' }
            requires :package_username, type: String, regexp: CONAN_REVISION_USER_CHANNEL_REGEX, desc: 'Package username', documentation: { example: 'my-group+my-project' }
            requires :package_channel, type: String, regexp: CONAN_REVISION_USER_CHANNEL_REGEX, desc: 'Package channel', documentation: { example: 'stable' }
          end
          namespace 'conans/:package_name/:package_version/:package_username/:package_channel', requirements: PACKAGE_REQUIREMENTS do
            after_validation do
              check_username_channel
            end

            # Maps to path: recipe
            route_setting :authentication, job_token_allowed: true, basic_auth_personal_access_token: true
            delete urgency: :low do
              # Remove all revisions, packages and package revisions (parent folder). See remove_recipe

              # conans/{name}/{version}/{username}/{channel}
            end

            # Maps to path: recipe_latest
            route_setting :authentication, job_token_allowed: true, basic_auth_personal_access_token: true
            get 'latest' urgency: :low do
              # Gets a JSON for the latest revision of a recipe. See get_latest_recipe_reference

              # conans/{package_name}/{package_version}/{package_username}/{package_channel}/latest
            end

            # Maps to path: common_search_packages
            route_setting :authentication, job_token_allowed: true, basic_auth_personal_access_token: true
            get 'search' urgency: :low do
              # conans/{package_name}/{package_version}/{package_username}/{package_channel}/search
            end

            namespace 'revisions' do
              # Maps to path: recipe_revisions
              route_setting :authentication, job_token_allowed: true, basic_auth_personal_access_token: true
              get urgency: :low do
                # Gets a JSON with all the revisions for the specified recipe. See get_recipe_revisions_references

                # conans/{package_name}/{package_version}/{package_username}/{package_channel}/revisions
              end

              params do
                requires :recipe_revision, type: String, regexp: CONAN_REVISION_REGEX
              end
              namespace ':recipe_revision' do
                # Maps to path: recipe_revision
                route_setting :authentication, job_token_allowed: true, basic_auth_personal_access_token: true
                delete urgency: :low do
                  # Remove any existing conanfiles or its packages created. See remove_recipe

                  # conans/{package_name}/{package_version}/{package_username}/{package_channel}/revisions/{recipe_revision}
                end

                # Maps to path: recipe_revision_files
                route_setting :authentication, job_token_allowed: true, basic_auth_personal_access_token: true
                get 'files' do
                  # Get the list of files for the recipe. See get_recipe_file_list

                  # conans/{package_name}/{package_version}/{package_username}/{package_channel}/revisions/{recipe_revision}/files
                end

                # Maps to path: recipe_revision_file
                route_setting :authentication, job_token_allowed: true, basic_auth_personal_access_token: true
                params do
                  requires :file_path, type: String
                end
                get 'files/:file_path' do
                  # Download a file of the recipe. See get_recipe_file

                  # conans/{package_name}/{package_version}/{package_username}/{package_channel}/revisions/{recipe_revision}/files/{file_path}
                end

                # Maps to path: recipe_revision_file
                route_setting :authentication, job_token_allowed: true, basic_auth_personal_access_token: true
                params do
                  requires :file_path, type: String
                end
                put 'files/:file_path' do
                  # Upload a file to the recipe. See upload_recipe_file

                  # conans/{package_name}/{package_version}/{package_username}/{package_channel}/revisions/{recipe_revision}/files/{file_path}
                end

                # Maps to path: common_search_packages_revision
                route_setting :authentication, job_token_allowed: true, basic_auth_personal_access_token: true
                get 'search' urgency: :low do
                  # conans/{package_name}/{package_version}/{package_username}/{package_channel}/revisions/{recipe_revision}/search
                end

                namespace 'packages' do
                  # Maps to path: packages_revision
                  route_setting :authentication, job_token_allowed: true, basic_auth_personal_access_token: true
                  delete urgency: :low do
                    # Remove all the packages of the the specific recipe revision. See remove_all_packages

                    # conans/{package_name}/{package_version}/{package_username}/{package_channel}/revisions/{recipe_revision}/packages
                  end

                  params do
                    requires :conan_package_reference, type: String, desc: 'Conan Package ID', documentation: { example: '103f6067a947f366ef91fc1b7da351c588d1827f' }
                  end
                  namespace ':conan_package_reference' do
                    # Maps to path: package_recipe_revision
                    route_setting :authentication, job_token_allowed: true, basic_auth_personal_access_token: true
                    delete urgency: :low do
                      # Remove all the package revisions of the specific recipe revision. See remove_package

                      # conans/{package_name}/{package_version}/{package_username}/{package_channel}/revisions/{recipe_revision}/packages/{conan_package_reference}
                    end

                    # Maps to path: package_revision_latest
                    route_setting :authentication, job_token_allowed: true, basic_auth_personal_access_token: true
                    get 'latest' urgency: :low do
                      # Gets a JSON for the latest revision of a package. See get_latest_package_reference

                      # conans/{package_name}/{package_version}/{package_username}/{package_channel}/revisions/{recipe_revision}/packages/{conan_package_reference}/latest
                    end

                    namespace 'revisions' do
                      # Maps to path: package_revisions
                      route_setting :authentication, job_token_allowed: true, basic_auth_personal_access_token: true
                      get urgency: :low do
                        # Get a JSON with the revisions for a specified recipe revision. See get_package_revisions_references

                        # conans/{package_name}/{package_version}/{package_username}/{package_channel}/revisions/{recipe_revision}/packages/{conan_package_reference}/revisions
                      end

                      params do
                        requires :package_revision, type: String, desc: 'Conan Package ID', documentation: { example: '103f6067a947f366ef91fc1b7da351c588d1827f' }
                      end
                      namespace ':package_revision' do
                        # Maps to path: package_revision
                        route_setting :authentication, job_token_allowed: true, basic_auth_personal_access_token: true
                        delete urgency: :low do
                          # Remove the specific package revision of the specific recipe revision. See remove_package

                          # conans/{package_name}/{package_version}/{package_username}/{package_channel}/revisions/{recipe_revision}/packages/{conan_package_reference}/revisions/{p_revision}
                        end

                        # Maps to path: package_revision_files
                        route_setting :authentication, job_token_allowed: true, basic_auth_personal_access_token: true
                        get 'files' urgency: :low do
                          # Return the list of files of the package. See get_package_file_list

                          # conans/{package_name}/{package_version}/{package_username}/{package_channel}/revisions/{recipe_revision}/packages/{conan_package_reference}/revisions/{p_revision}/files
                        end

                        # Maps to path: package_revision_file
                        route_setting :authentication, job_token_allowed: true, basic_auth_personal_access_token: true
                        params do
                          requires :file_path, type: String
                        end
                        get 'files/:file_path' urgency: :low do
                          # Download the file of the package. See get_package_file

                          # conans/{package_name}/{package_version}/{package_username}/{package_channel}/revisions/{recipe_revision}/packages/{conan_package_reference}/revisions/{p_revision}/files/{file_path}
                        end

                        # Maps to path: package_revision_file
                        route_setting :authentication, job_token_allowed: true, basic_auth_personal_access_token: true
                        params do
                          requires :file_path, type: String
                        end
                        put 'files/:file_path' urgency: :low do
                          # Upload a file to the package. See upload_package_file

                          # conans/{package_name}/{package_version}/{package_username}/{package_channel}/revisions/{recipe_revision}/packages/{conan_package_reference}/revisions/{p_revision}/files/{file_path}
                        end
                      end
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end
end
