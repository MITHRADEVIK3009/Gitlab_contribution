# frozen_string_literal: true

require 'spec_helper'

RSpec.describe API::Conan::V2::ProjectPackages, feature_category: :package_registry do
  include_context 'conan api setup'

  let(:project_id) { project.id }

  describe "GET /api/v4/projects/:id/packages/conan/v2/conans/:package_name/:package_version/:package_username" \
    "/:package_channel/revisions/:recipe_revision/files/:filename" do
    let(:url) do
      "/projects/#{project.id}/packages/conan/v2/conans/:package_name/:package_version/:package_username/" \
        "/:package_channel/revisions/:recipe_revision/files/:filename"
    end

    it_behaves_like 'conan FIPS mode' do
      let(:params) { { q: package.conan_recipe } }

      subject { get api(url), params: params }
    end
  end

  describe 'GET /api/v4/projects/:id/packages/conan/v2/users/check_credentials' do
    let(:url) { "/projects/#{project.id}/packages/conan/v1/users/check_credentials" }

    it_behaves_like 'conan check_credentials endpoint'
  end
end
