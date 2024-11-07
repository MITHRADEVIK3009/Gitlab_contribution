# frozen_string_literal: true

require 'spec_helper'

RSpec.describe API::Conan::V2::ProjectPackages, feature_category: :package_registry do
  include_context 'conan api setup'

  describe "GET /api/v4/projects/:id/packages/conan/v2/conans/:package_name/:package_version/:package_username/" \
    ":package_channel/revisions/:recipe_revision/files/:file_name" do
    include_context 'conan file download endpoints'
    let(:project_id) { project.id }
    let(:recipe_revision) { metadata.recipe_revision_value }
    let(:file_name) { recipe_file.file_name }

    let(:url) do
      "/projects/#{project_id}/packages/conan/v2/conans/#{recipe_path}/revisions/#{recipe_revision}/files/#{file_name}"
    end

    subject(:get_request) { get api(url), headers: headers }

    context 'with a valid job token' do
      let(:headers) { { 'Authorization' => "Bearer Token" } }
      let(:job_token) { 'valid_job_token' }

      before do
        allow(Gitlab::Auth::OAuth::Provider).to receive(:authentication).with(anything, 'job').and_return(true)
      end

      it 'authorizes the request' do
        get_request
        expect(response).not_to have_gitlab_http_status(:unauthorized)
      end
    end

    context 'with a valid personal access token' do
      let(:headers) { { 'Authorization' => "Bearer Personal Access-Token" } }
      let(:personal_access_token) { 'valid_personal_access_token' }

      before do
        allow(Gitlab::Auth::OAuth::Provider).to receive(:authentication)
        .with(anything, 'personal_access_token').and_return(true)
      end

      it 'authorizes the request' do
        get_request
        expect(response).not_to have_gitlab_http_status(:unauthorized)
      end
    end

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

    describe 'error handling' do
      context 'when ActiveRecord::RecordInvalid error occurs' do
        let(:invalid_project) { build(:project, name: nil).tap(&:validate) }

        # rubocop:disable RSpec/AnyInstanceOf -- Disabled temporary revisit in next refactor
        before do
          allow_any_instance_of(API::Helpers::PackagesManagerClientsHelpers).to receive(:require_packages_enabled!)
          .and_raise(ActiveRecord::RecordInvalid.new(invalid_project))
        end
        # rubocop:enable RSpec/AnyInstanceOf -- Disabled temporary revisit in next refactor

        it 'rescues the error and renders a 400 Bad Request response with message' do
          get_request
          expect(response).to have_gitlab_http_status(:bad_request)
          expect(json_response['message']).to be_present
        end
      end
    end
  end
end
