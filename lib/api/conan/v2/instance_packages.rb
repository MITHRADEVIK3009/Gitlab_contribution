# frozen_string_literal: true

# Conan Instance-Level Package Manager Client API
module API
  module Conan
    module V2
      class InstancePackages < ::API::Base
        namespace 'packages/conan/v2' do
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
