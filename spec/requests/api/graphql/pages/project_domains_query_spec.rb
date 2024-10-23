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
      # domain with certificate,
      create(:pages_domain, :with_certificate, project: project),
      # domain with auto_ssl_enabled
      create(:pages_domain, :with_auto_ssl_enabled, project: project),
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
            'id' => expected_domain.to_global_id.to_s,
            'domain' => expected_domain.domain,
            'url' => expected_domain.url,
            'certificate' => expected_domain.certificate.present?,
            'autoSslEnabled' => expected_domain.auto_ssl_enabled?,
            'verificationStatus' => expected_domain.verification_status,
            'verificationStatusReason' => expected_domain.verification_status_reason,
            'enabledUntil' => expected_domain.enabled_until&.iso8601,
            'enabledForever' => expected_domain.enabled_forever?,
            'project' => { 'id' => project.to_global_id.to_s }
          })
        )
      end

      it 'returns the correct count' do
        expect(graphql_data_at(:project, :pages_domains, :count)).to eq(4)
      end
    end
  end
end
