# frozen_string_literal: true

# Conan Instance-Level Package Manager Client API
module API
  module Conan
    module V1
      class InstancePackages < ::API::Base
        namespace 'packages/conan/v1' do
          include ::API::Concerns::Packages::Conan::V1Endpoints

          helpers do
            def search_project
              nil
            end

            def x_conan_server_capabilities_header
              return [] unless Feature.enabled?(:conan_package_revisions_support_instance_level,
                Feature.current_request)

              ['revisions']
            end
          end
        end
      end
    end
  end
end
