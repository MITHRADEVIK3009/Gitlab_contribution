# frozen_string_literal: true

require 'spec_helper'
RSpec.describe API::Conan::V2::ProjectPackages, feature_category: :package_registry do
  include_context 'conan api setup'
  let(:project_id) { project.id }

  shared_examples 'accept get request on private project with access to package registry for everyone' do
    subject { get api(url) }

    before do
      project.update!(visibility_level: Gitlab::VisibilityLevel::PRIVATE)
      project.project_feature.update!(package_registry_access_level: ProjectFeature::PUBLIC)
    end

    it_behaves_like 'returning response status', :ok
  end

  describe 'GET /projects/:id/packages/conan/v2/conans/:package_name' \
    '/package_version/:package_username/:package_channel/revisions' \
    '/:recipe_revision/files/' do
    let(:url) do
      "/projects/#{project.id}/packages/conan/v2/conans/#{package.name}/#{package.version}/#{package.conan_username}" \
        "/#{package.conan_channel}/revisions/#{package.revision}/files"
    end

    context 'when package does not exist' do
      it 'returns 404 not found' do
        get api("/projects/#{project.id}/packages/conan/v2/conans/non_existing/1.0/user/channel/revisions/123/files")

        expect(response).to have_gitlab_http_status(:not_found)
      end
    end
  end

  describe 'GET /api/v4/projects/:id/packages/conan/v2/users/check_credentials' do
    before do
      project.update!(visibility_level: Gitlab::VisibilityLevel::PRIVATE)
      project.project_feature.update!(package_registry_access_level: ProjectFeature::PUBLIC)
    end

    let(:url) { "/projects/#{project.id}/packages/conan/v2/users/check_credentials" }

    it_behaves_like 'conan check_credentials endpoint'
  end
end
