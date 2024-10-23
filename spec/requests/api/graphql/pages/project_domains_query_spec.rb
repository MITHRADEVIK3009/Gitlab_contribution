# frozen_string_literal: true

require 'spec_helper'

RSpec.describe 'Project Pages Domains query', feature_category: :pages do
  include GraphqlHelpers

  let_it_be(:project_maintainer) { create(:user) }
  let_it_be(:project_developer) { create(:user) }
  let_it_be(:project) { create(:project, maintainers: project_maintainer, developers: project_developer) }
  let_it_be(:pages_domains) do
    [
      # primary domain
      create(:pages_domain, project: project),
      # secondary domain
      create(:pages_domain, project: project),
    ]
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
            'id' => domain.to_global_id.to_s,
            'domain' => domain.domain,
            'certificate' => domain.certificate,
            'verifiedAt' => domain.verified_at.iso8601,
            'enabledUntil' => domain.enabled_until.iso8601,
            'removeAt' => domain.remove_at.iso8601,
            'autoSslEnabled' => domain.auto_ssl_enabled,
            'certificateValidNotBefore' => domain.certificate_valid_not_before.iso8601,
            'certificateValidNotAfter' => domain.certificate_valid_not_after.iso8601,
            'certificateSource' => domain.certificate_source,
            'wildcard' => domain.wildcard,
            'autoSslFailed' => domain.auto_ssl_failed
          })
        )
      end

      it 'returns the correct count' do
        expect(graphql_data_at(:project, :pages_domains, :count)).to eq(2)
      end
    end
  end
end
