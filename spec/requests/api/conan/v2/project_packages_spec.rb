# frozen_string_literal: true

require 'spec_helper'

RSpec.describe API::Conan::V2::ProjectPackages, feature_category: :package_registry do
  include_context 'conan api setup'

  describe "GET /api/v4/projects/:id/packages/conan/v2/conans/:package_name/:package_version/:package_username/" \
    ":package_channel/revisions/:recipe_revision/files/:file_name" do
    include_context 'conan file download endpoints'
    let(:project_id) { project.id }
    let(:package_recipe_path) { package.recipe_path }
    let(:recipe_revision) { metadata.recipe_revision_value }
    let(:file_name) { recipe_file.file_name }

    let(:url) do
      "/projects/#{project_id}/packages/conan/v2/conans/#{recipe_path}/revisions/#{recipe_revision}/files/#{file_name}"
    end

    subject(:get_request) { get api(url), headers: headers }

    context 'when feature flag is disabled' do
      before do
        stub_feature_flags(conan_package_revisions_support: false)
      end

      it 'returns 404 Not Found' do
        get_request
        expect(response).to have_gitlab_http_status(:not_found)
        expect(json_response['message']).to eq("'conan_package_revisions_support' feature flag is disabled")
      end
    end

    it_behaves_like 'project not found by project id'

    it "returns not found for now" do
      get_request
      expect(response).to have_gitlab_http_status(:not_found)
      expect(json_response['message']).to eq("Not supported")
    end
  end
end
