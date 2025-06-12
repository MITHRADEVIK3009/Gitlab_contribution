# frozen_string_literal: true

# Conan Instance-Level Package Manager Client API
module API
  module Conan
    module V2
      class InstancePackages < ::API::Base
        namespace 'packages/conan/v2' do
          before do
            if Feature.disabled?(:conan_package_revisions_support_instance_level, Feature.current_request)
              not_found!("'conan_package_revisions_support_instance_level' feature flag is disabled")
            end
          end

          include ::API::Concerns::Packages::Conan::V2Endpoints

          helpers do
            def search_project
              nil
            end
          end
        end
      end
    end
  end
end
