# frozen_string_literal: true

# Conan Project-Level Package Manager Client API
module API
  module Conan
    module V2
      class ProjectPackages < ::API::Base
        params do
          requires :id, types: [String, Integer], desc: 'The ID or URL-encoded path of the project'
        end

        resource :projects, requirements: API::NAMESPACE_OR_PROJECT_REQUIREMENTS do
          namespace ':id/packages/conan/v2' do
            include ::API::Concerns::Packages::Conan::V2Endpoints
          end
        end
      end
    end
  end
end
