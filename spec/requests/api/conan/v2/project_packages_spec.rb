# frozen_string_literal: true

require 'spec_helper'

RSpec.describe API::Conan::V2::ProjectPackages, feature_category: :package_registry do
  include_context 'conan api setup'
  let(:project_id) { project.id }

  describe 'GET /projects/:id/packages/conan/v2/conans/:package_name' \
    '/package_version/:package_username/:package_channel/revisions' \
    '/:recipe_revision/files/filename' do
    let(:url) do
      "/projects/#{project.id}/packages/conan/v2/conans/#{package.name}/#{package.version}/user/channel/revisions/" \
        "revision/files/filename.txt"
    end

    let(:invalid_package_name) { 'invalid/package' }
    let(:invalid_package_version) { '1/0/0' }
    let(:invalid_package_username) { 'user/name' }
    let(:invalid_package_channel) { 'channel/name' }

    subject(:get_request) { get api(url), headers: headers }

    before do
      stub_feature_flags(conan_package_revisions_support: true)
    end

    context 'with invalid parameters' do
      it 'rejects invalid package name' do
        expect(invalid_package_name)
          .not_to match(::API::Concerns::Packages::Conan::SharedEndpoints::PACKAGE_COMPONENT_REGEX)
      end

      it 'rejects invalid package version' do
        expect(invalid_package_version)
          .not_to match(::API::Concerns::Packages::Conan::SharedEndpoints::PACKAGE_COMPONENT_REGEX)
      end

      it 'rejects invalid package username' do
        expect(invalid_package_username)
          .not_to match(::API::Concerns::Packages::Conan::SharedEndpoints::CONAN_REVISION_USER_CHANNEL_REGEX)
      end

      it 'rejects invalid package channel' do
        expect(invalid_package_channel)
          .not_to match(::API::Concerns::Packages::Conan::SharedEndpoints::CONAN_REVISION_USER_CHANNEL_REGEX)
      end
    end

    it_behaves_like 'project not found by project id'

    it "returns not found with FF enabled" do
      get_request
      expect(response).to have_gitlab_http_status(:not_found)
    end
  end
end
