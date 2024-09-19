# frozen_string_literal: true

# Conan Instance-Level Package Manager Client API
module API
  module Conan
    module V2
      class InstancePackages < ::API::Base
        helpers do
          def search_project
            nil
          end

          def x_conan_server_capabilities_header
            ['revisions']
          end
        end

        namespace 'packages/conan/v2' do
          include ::API::Concerns::Packages::Conan::ConanEndpoints
        end
      end
    end
  end
end
