# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Groups::Registry::RepositoriesController, feature_category: :container_registry do
  let_it_be_with_reload(:group) { create(:group) }
  let_it_be(:user) { create(:user, reporter_of: group) }

  before do
    stub_container_registry_config(enabled: true)
    # Config in GitLab CI pipeline
    # stub_container_registry_config(enabled: false, host: "example.com", port: nil, api_url: "http://localhost:5000/",
    #   key: nil, issuer: nil,
    #   host_port: "example.com", path: "/builds/gitlab-community/gitlab/shared/registry", notifications: [])

    # Config locally
    # stub_container_registry_config(enabled: true, host: "example.com", port: nil, api_url: "http://localhost:5000/",
    #   key: 'spec/fixtures/x509_certificate_pk.key', issuer: nil,
    #   host_port: "example.com", path: "/builds/gitlab-community/gitlab/shared/registry", notifications: [])
    stub_container_registry_tags(repository: :any, tags: [])
    stub_container_registry_info

    login_as(user)
  end

  describe 'GET groups/:group_id/-/container_registries.json' do
    subject do
      get group_container_registries_path(group, format: :json)
      response
    end

    it { is_expected.to have_gitlab_http_status(:ok) }

    it 'avoids N+1 queries' do
      project = create(:project, group: group)
      create(:container_repository, project: project)
      endpoint = group_container_registries_path(group, format: :json)

      control = ActiveRecord::QueryRecorder.new(skip_cached: false) { get(endpoint) }

      create_list(:project, 2, group: group).each do |project|
        create_list(:container_repository, 2, project: project)
      end

      expect { get(endpoint) }.not_to exceed_all_query_limit(control)

      # sanity check that response is 200
      expect(response).to have_gitlab_http_status(:ok)
      repositories = json_response
      expect(repositories.count).to eq(5)
    end
  end
end
