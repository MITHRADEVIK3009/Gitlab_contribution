# frozen_string_literal: true

# Conan Instance-Level Package Manager Client API
module API
  class ConanInstancePackages < ::API::Base
    namespace 'packages/conan/v1' do
      include ::API::Concerns::Packages::ConanEndpoints
    end

    namespace 'packages/conan/v2' do
      include ::API::Concerns::Packages::ConanV2Endpoints
    end
  end
end
