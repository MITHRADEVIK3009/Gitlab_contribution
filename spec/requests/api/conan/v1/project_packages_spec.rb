# frozen_string_literal: true

require 'spec_helper'

RSpec.describe API::Conan::V1::ProjectPackages, feature_category: :package_registry do
  include_context 'conan api setup'

  let(:project_id) { project.id }

  shared_examples 'accept get request on private project with access to package registry for everyone' do
    subject { get api(url) }

    it_behaves_like 'returning response status', :ok
  end

  describe 'GET /api/v4/projects/:id/packages/conan/v1/ping' do
    let(:url) { "/projects/#{project.id}/packages/conan/v1/ping" }

    before do
      project.update!(visibility_level: Gitlab::VisibilityLevel::PRIVATE)
      project.project_feature.update!(package_registry_access_level: ProjectFeature::PUBLIC)
    end

    it 'responds with 200 OK when ping' do
      get api(url)
      expect(response).to have_gitlab_http_status(:ok)
      expect(response.headers['X-Conan-Server-Capabilities']).to eq("revisions")
    end

    context 'when the conan_package_revisions_support FF is disabled' do
      before do
        stub_feature_flags(conan_package_revisions_support: false)
      end

      it 'contains "" in the X-Conan-Server-Capabilities header' do
        get api(url), headers: headers

        expect(response.headers['X-Conan-Server-Capabilities']).to eq('')
      end
    end
  end

  describe 'GET /api/v4/projects/:id/packages/conan/v1/conans/search' do
    let(:url) { "/projects/#{project.id}/packages/conan/v1/conans/search" }

    using RSpec::Parameterized::TableSyntax

    subject { json_response['results'] }

    context 'with a public project' do
      before do
        project.update!(visibility: 'public')

        # Do not pass the HTTP_AUTHORIZATION header,
        # in order to test that this public project's packages
        # are visible to anonymous search.
        get api(url), params: params
      end

      context 'when it returns packages with a matching name' do
        let(:params) { { q: package.conan_recipe } }

        it { is_expected.to contain_exactly(package.conan_recipe) }
      end

      context 'when it returns packages using a * wildcard' do
        let(:params) { { q: "#{package.name[0, 3]}*" } }

        it { is_expected.to contain_exactly(package.conan_recipe) }
      end

      context 'when it does not return non-matching packages' do
        let(:params) { { q: "foo" } }

        it { is_expected.to be_blank }
      end
    end

    context 'with a private project' do
      let(:params) { { q: "#{package.name[0, 3]}*" } }

      where(:role, :packages_visible) do
        :maintainer | true
        :developer  | true
        :reporter   | true
        :guest      | false
        :anonymous  | false
      end

      with_them do
        before do
          project.update!(visibility: 'private')
          project.team.truncate
          user.project_authorizations.delete_all
          project.add_member(user, role) unless role == :anonymous

          get api(url), params: params, headers: headers
        end

        if params[:packages_visible]
          it { is_expected.to contain_exactly(package.conan_recipe) }
        else
          it { is_expected.to be_blank }
        end
      end
    end

    ##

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

  describe 'GET /api/v4/projects/:id/packages/conan/v1/users/authenticate' do
    let(:url) { "/projects/#{project.id}/packages/conan/v1/users/authenticate" }

    it_behaves_like 'conan authenticate endpoint'
  end

  describe 'GET /api/v4/projects/:id/packages/conan/v1/users/check_credentials' do
    let(:url) { "/projects/#{project.id}/packages/conan/v1/users/check_credentials" }

    it_behaves_like 'conan check_credentials endpoint'
  end
end
