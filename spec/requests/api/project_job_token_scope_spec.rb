# frozen_string_literal: true

require 'spec_helper'

RSpec.describe API::ProjectJobTokenScope, feature_category: :projects do
  let_it_be(:project) { create(:project) }
  let_it_be(:user) { create(:user) }
  # let_it_be(:project_member) { create(:project_member, :developer, user: user3, project: project) }

  describe 'GET /projects/:id/job_token_scope' do
    let(:api_path) { "/projects/#{project.id}/job_token_scope" }

    context 'when unauthenticated' do
      it 'does not return ci cd settings of job token for private projects' do
        private_project = create(:project, :private)

        get api("/projects/#{private_project.id}/job_token_scope")

        expect(response).to have_gitlab_http_status(:unauthorized)
      end

      it 'does not return ci cd settings of job token for public projects' do
        public_project = create(:project, :public)

        get api("/projects/#{public_project.id}/job_token_scope")

        expect(response).to have_gitlab_http_status(:unauthorized)
      end
    end

    context 'when authenticated as project maintainer ' do
      before_all { project.add_maintainer(user) }

      it 'returns ci cd settings for job token scope' do
        get api(api_path, user)

        expect(response).to have_gitlab_http_status(:ok)
        expect(json_response).to include("inbound_enabled" => true, "outbound_enabled" => false)
      end

      it 'returns the correct ci cd settings for job token scope after change' do
        project.ci_cd_settings.update!(inbound_job_token_scope_enabled: false)

        get api(api_path, user)

        expect(response).to have_gitlab_http_status(:ok)
        expect(json_response).to include("inbound_enabled" => false, "outbound_enabled" => false)
      end
    end

    context 'when authenticated as regular project member' do
      before_all { project.add_developer(user) }

      it 'returns the fetch statistics of the last 30 days' do
        get api(api_path, user)

        expect(response).to have_gitlab_http_status(:forbidden)
      end
    end

    context 'when project is public' do
      let_it_be(:project) { create(:project, :public) }

      it 'returns not_found and no ci cd settings of job token' do
        get api(api_path, user)

        expect(response).to have_gitlab_http_status(:forbidden)
      end
    end

    context 'when authenticated as no project member' do
      let(:non_project_member) { create(:user) }

      it 'returns not_found and no ci cd settings of job token' do
        get api(api_path, non_project_member)

        expect(response).to have_gitlab_http_status(:not_found)
      end
    end
  end
end
