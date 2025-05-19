# frozen_string_literal: true

require 'spec_helper'

RSpec.describe 'Project Pages Domains query', feature_category: :pages do
  include GraphqlHelpers

  let_it_be(:project_maintainer) { create(:user) }
  let_it_be(:project_developer) { create(:user) }
  let_it_be(:project) { create(:project, maintainers: project_maintainer, developers: project_developer) }
  let_it_be(:pages_domain) do
    create(:pages_domain, project: project, verified_at: Time.current)
  end

  let(:query) do
    <<~GRAPHQL
      query GetProjectWithPagesDomains {
        project(fullPath: "#{project.full_path}") {
          pagesDomains {
            id
            domain
<<<<<<< HEAD
            autoSslEnabled
            autoSslFailed
=======
            autoSsl {
              enabled
              failed
            }
>>>>>>> 4a3bc65ac4d6 (Implement PagesDomain GraphQL types with nested structure)
            certificate {
              certificate
              source
              validity {
                after
                before
              }
            }
            enabledUntil
            verifiedAt
            removeAt
            wildcard
          }
        }
      }
    GRAPHQL
  end

  before do
    post_graphql(query, current_user: current_user)
  end

  subject(:pages_domains_data) { graphql_data_at(:project, :pages_domains) }

  context 'when the user is authorized' do
    let(:current_user) { project_maintainer }

    it 'returns a domain with all of the expected fields' do
      expect(pages_domains_data).to contain_exactly(
        {
          'id' => "gid://gitlab/PagesDomain/#{pages_domain.id}",
          'domain' => pages_domain.domain,
<<<<<<< HEAD
          'autoSslEnabled' => pages_domain.auto_ssl_enabled,
          'autoSslFailed' => pages_domain.auto_ssl_failed,
=======
          'autoSsl' => {
            'enabled' => pages_domain.auto_ssl_enabled,
            'failed' => pages_domain.auto_ssl_failed
          },
>>>>>>> 4a3bc65ac4d6 (Implement PagesDomain GraphQL types with nested structure)
          'certificate' => {
            'certificate' => pages_domain.certificate,
            'source' => pages_domain.certificate_source&.upcase,
            'validity' => {
              'after' => pages_domain.certificate_valid_not_after&.iso8601,
              'before' => pages_domain.certificate_valid_not_before&.iso8601
            }
          },
          'enabledUntil' => pages_domain.enabled_until&.iso8601,
          'verifiedAt' => pages_domain.verified_at&.iso8601,
          'removeAt' => pages_domain.remove_at&.iso8601,
          'wildcard' => pages_domain.wildcard
        }
      )
    end
  end

  context 'when the user is not authorized' do
    let(:current_user) { project_developer }

    it 'does not return the pages domain' do
      expect(pages_domains_data).to be_blank
    end
  end
end
