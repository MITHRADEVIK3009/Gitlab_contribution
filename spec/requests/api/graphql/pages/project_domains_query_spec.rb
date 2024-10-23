# frozen_string_literal: true

require 'spec_helper'

RSpec.describe 'Project Pages Domains query', feature_category: :pages do
  include GraphqlHelpers

  let_it_be(:project_maintainer) { create(:user) }
  let_it_be(:project_developer) { create(:user) }
  let_it_be(:project) { create(:project, maintainers: project_maintainer, developers: project_developer) }
  let_it_be(:pages_domains) do
    Array.new(2) { create(:pages_domain, project: project) }
  end

  let(:query) do
    <<~GRAPHQL
      query GetProjectWithPagesDomains {
        project(fullPath: "#{project.full_path}") {
          pagesDomains(#{pages_domains_arguments}) {
            count
            pageInfo {
              endCursor
              hasNextPage
              hasPreviousPage
              startCursor
            }
            edges {
              cursor
              node {
                #{all_graphql_fields_for('PagesDomain', max_depth: 1)}
              }
            }
          }
        }
      }
    GRAPHQL
  end

  let(:pages_domains_arguments) { 'first: 10' }
  let(:domains_response) do
    graphql_data_at(:project, :pages_domains, :edges)
  end

  before do
    post_graphql(query, current_user: current_user)
  end

  describe 'user is authorized' do
    let(:current_user) { project_maintainer }
    let(:expected_domain) { pages_domains[0] }

    describe 'response' do
      it 'returns a deployment with all of the expected fields' do
        expect(domains_response).to contain_exactly(
          a_hash_including('node' => {
            'id' => expected_domain.to_global_id.to_s,
            'domain' => expected_domain.domain,
            'certificate' => expected_domain.certificate,
            'verifiedAt' => expected_domain.verified_at.iso8601,
            'enabledUntil' => expected_domain.enabled_until.iso8601,
            'removeAt' => expected_domain.remove_at.iso8601,
            'autoSslEnabled' => expected_domain.auto_ssl_enabled,
            'certificateValidNotBefore' => expected_domain.certificate_valid_not_before.iso8601,
            'certificateValidNotAfter' => expected_domain.certificate_valid_not_after.iso8601,
            'certificateSource' => expected_domain.certificate_source,
            'wildcard' => expected_domain.wildcard,
            'autoSslFailed' => expected_domain.auto_ssl_failed
          })
        )
      end

      it 'returns the correct count' do
        expect(graphql_data_at(:project, :pages_domains, :count)).to eq(2)
      end
    end
  end

  describe 'user is not authorized' do
    let(:current_user) { project_developer }

    it 'returns an empty response' do
      expect(domains_response).to be_empty
    end

    it 'returns a count of 0' do
      expect(graphql_data_at(:project, :pages_domains, :count)).to eq(0)
    end
  end

  describe 'pagination' do
    let(:pages_domains_arguments) { 'first: 1' }

    it 'returns the first page of results' do
      expect(domains_response.size).to eq(1)
      expect(domains_response.first['node']['id']).to eq(pages_domains.first.to_global_id.to_s)
    end

    it 'returns the correct pageInfo' do
      page_info = graphql_data_at(:project, :pages_domains, :pageInfo)
      expect(page_info['hasNextPage']).to be_truthy
      expect(page_info['hasPreviousPage']).to be_falsey
    end
  end
end
