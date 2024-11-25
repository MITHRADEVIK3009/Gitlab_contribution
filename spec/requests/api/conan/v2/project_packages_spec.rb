# frozen_string_literal: true

require 'spec_helper'

RSpec.shared_examples 'validate parameters' do |param_to_validate, param_value|
  case param_to_validate
  when 'recipe_revision'
    let(:recipe_revision) { param_value }
  when 'file_name'
    let(:file_name) { param_value }
  else
    let(:recipe_path) { param_value }
  end

  context "with invalid #{param_to_validate}" do
    it 'returns 400 Bad Request' do
      get api(url), headers: headers
      expect(response).to have_gitlab_http_status(:bad_request)
      expect(json_response['error']).to include(param_to_validate)
    end
  end
end

RSpec.describe API::Conan::V2::ProjectPackages, feature_category: :package_registry do
  include_context 'conan api setup'

  describe 'GET /api/v4/projects/:id/packages/conan/v2/conans/:package_name/:package_version/:package_username/' \
    ':package_channel/revisions/:recipe_revision/files/:file_name' do
    include_context 'conan file download endpoints'
    let(:project_id) { project.id }
    let(:recipe_revision) { Digest::MD5.hexdigest('valid_recipe_revision') } # rubocop:disable Fips/MD5 -- The conan registry is not FIPS compliant
    let(:file_name) { recipe_file.file_name }

    let(:url) do
      "/projects/#{project_id}/packages/conan/v2/conans/#{recipe_path}/revisions/#{recipe_revision}/files/#{file_name}"
    end

    subject(:get_request) { get api(url), headers: headers }

    describe 'parameter validation' do
      it_behaves_like 'validate parameters', 'package_name', 'pac$kage-1/1.0.0/namespace1+project-1/stable'
      it_behaves_like 'validate parameters', 'package_version', 'package-1/1.0.$/namespace1+project-1/stable'
      it_behaves_like 'validate parameters', 'package_channel', 'package-1/1.0.0/namespace1+project-1/$table'
      it_behaves_like 'validate parameters', 'recipe_revision', 'revision@123'
      it_behaves_like 'validate parameters', 'file_name', 'invalid_file.txt'

      context 'when all parameters are missing' do
        let(:url) { "/projects/#{project_id}/packages/conan/v2/conans" }

        it 'returns 404 Not Found' do
          get_request
          expect(response).to have_gitlab_http_status(:not_found)
        end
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

    it 'returns not found for now' do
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
