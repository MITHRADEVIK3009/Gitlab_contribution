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
            include ::API::Concerns::Packages::ConanEndpoints
          end
        end
      end
    end
  end
end
