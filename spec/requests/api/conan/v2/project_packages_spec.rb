# frozen_string_literal: true

require 'spec_helper'

RSpec.describe API::Conan::V2::ProjectPackages, feature_category: :package_registry do
  include_context 'conan api setup'
  describe 'GET /api/v4/projects/:id/packages/conan/v2/conans/:package_name/:package_version/:package_username/' \
    ':package_channel/revisions' do
    let(:project_id) { project.id }
    let(:recipe_path) { package.conan_recipe_path }
    let(:url) { "/projects/#{project_id}/packages/conan/v2/conans/#{recipe_path}/revisions" }

    subject(:get_request) { get api(url), headers: headers }

    it_behaves_like 'project not found by project id'

    context 'when packages feature disabled' do
      it 'responds with 404 Not Found' do
        stub_packages_setting(enabled: false)
        get api(url), headers: headers

        expect(response).to have_gitlab_http_status(:not_found)
      end
    end

    context 'when no revisions' do
      it 'returns empty revisions' do
        get_request
        expect(response).to have_gitlab_http_status(:ok)
        expect(json_response).to eq({ "reference" => "#{package.name}/#{package.version}@" \
                                        "#{package.conan_metadatum.package_username}/" \
                                        "#{package.conan_metadatum.package_channel}", "revisions" => [] })
      end
    end
  end

  describe 'GET /api/v4/projects/:id/packages/conan/v2/conans/:package_name/:package_version/:package_username/' \
    ':package_channel/revisions/:recipe_revision/files/:file_name' do
    include_context 'conan file download endpoints'
    let(:project_id) { project.id }
    let(:recipe_revision) { OpenSSL::Digest.hexdigest('MD5', 'valid_recipe_revision') }
    let(:file_name) { recipe_file.file_name }

    let(:url_suffix) { "#{recipe_path}/revisions/#{recipe_revision}/files/#{file_name}" }
    let(:url) { "/projects/#{project_id}/packages/conan/v2/conans/#{url_suffix}" }

    subject(:get_request) { get api(url), headers: headers }

    describe 'parameter validation' do
      using RSpec::Parameterized::TableSyntax

      let(:url_suffix) { "#{url_recipe_path}/revisions/#{url_recipe_revision}/files/#{url_file_name}" }

      where(:param_to_validate, :url_recipe_path, :url_recipe_revision, :url_file_name) do
        'package_name'     | 'pac$kage-1/1.0.0/namespace1+project-1/stable' | ref(:recipe_revision) | ref(:file_name)
        'package_version'  | 'package-1/1.0.$/namespace1+project-1/stable'  | ref(:recipe_revision) | ref(:file_name)
        'package_username' | 'package-1/1.0.0/name$pace1+project-1/stable'  | ref(:recipe_revision) | ref(:file_name)
        'package_channel'  | 'package-1/1.0.0/namespace1+project-1/$table'  | ref(:recipe_revision) | ref(:file_name)
        'recipe_revision'  | ref(:recipe_path)                              | 'invalid_revi$ion'    | ref(:file_name)
        'file_name'        | ref(:recipe_path)                              | ref(:recipe_revision) | 'invalid_file.txt'
      end

      with_them do
        it 'returns 400 Bad Request for invalid url' do
          get_request

          expect(response).to have_gitlab_http_status(:bad_request)
          expect(json_response['error']).to include(param_to_validate)
        end
      end
    end

    context 'when valid unimplemented url' do
      it_behaves_like 'returning response status with message', status: :not_found, message: 'Not supported'
    end

    context 'when feature flag is disabled' do
      before do
        stub_feature_flags(conan_package_revisions_support: false)
      end

      it_behaves_like 'returning response status with message', status: :not_found,
        message: "'conan_package_revisions_support' feature flag is disabled"
    end

    it_behaves_like 'project not found by project id'

    context 'when packages feature disabled' do
      before do
        stub_packages_setting(enabled: false)
      end

      it_behaves_like 'returning response status', :not_found
    end

    context 'in FIPS mode', :fips_mode do
      it_behaves_like 'returning response status', :not_found
    end
  end

  describe 'GET /api/v4/projects/:id/packages/conan/v2/conans/search' do
    let(:url) { "/projects/#{project.id}/packages/conan/v2/conans/search" }

    it_behaves_like 'conan search endpoint'

    it_behaves_like 'conan FIPS mode' do
      let(:params) { { q: package.conan_recipe } }

      subject { get api(url), params: params }
    end

    context 'with access to package registry for everyone' do
      before do
        project.update!(visibility_level: Gitlab::VisibilityLevel::PRIVATE)
        project.project_feature.update!(package_registry_access_level: ProjectFeature::PUBLIC)

        get api(url), params: params
      end

      subject { json_response['results'] }

      context 'with a matching name' do
        let(:params) { { q: package.conan_recipe } }

        it { is_expected.to contain_exactly(package.conan_recipe) }
      end

      context 'with a * wildcard' do
        let(:params) { { q: "#{package.name[0, 3]}*" } }

        it { is_expected.to contain_exactly(package.conan_recipe) }
      end
    end
  end
end
