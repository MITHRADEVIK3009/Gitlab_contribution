# frozen_string_literal: true

require 'spec_helper'

RSpec.describe API::ProjectJobTokenScope, feature_category: :secrets_management do
  describe 'GET /projects/:id/job_token_scope' do
    let_it_be(:project) { create(:project) }
    let_it_be(:user) { create(:user) }

    let(:get_job_token_scope_path) { "/projects/#{project.id}/job_token_scope" }

    context 'when unauthenticated user (missing user)' do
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

    context "when authenticated user as project member (maintainer)" do
      before_all { project.add_maintainer(user) }

      it 'returns ci cd settings for job token scope' do
        get api(get_job_token_scope_path, user)

        expect(response).to have_gitlab_http_status(:ok)
        expect(json_response).to include(
          "inbound_enabled" => true,
          "outbound_enabled" => false
        )
      end

      it 'returns the correct ci cd settings for job token scope after change' do
        project.reload.update!(ci_inbound_job_token_scope_enabled: false)

        get api(get_job_token_scope_path, user)

        expect(response).to have_gitlab_http_status(:ok)
        expect(json_response).to include(
          "inbound_enabled" => false,
          "outbound_enabled" => false
        )
      end

      it 'returns unauthorized and blank response when invalid auth credentials are given' do
        invalid_personal_access_token = build(:personal_access_token, user: user)

        get api(get_job_token_scope_path, user, personal_access_token: invalid_personal_access_token)

        expect(response).to have_gitlab_http_status(:unauthorized)
        expect(json_response).not_to include("inbound_enabled", "outbound_enabled")
      end
    end

    context "when authenticated user as project member (developer)" do
      before_all { project.add_developer(user) }

      it 'returns forbidden and no ci cd settings' do
        get api(get_job_token_scope_path, user)

        expect(response).to have_gitlab_http_status(:forbidden)
        expect(json_response).not_to include("inbound_enabled", "outbound_enabled")
      end
    end

    context 'when authenticated user accessing public project' do
      let_it_be(:project) { create(:project, :public) }

      it 'returns not_found and no ci cd settings of job token' do
        get api(get_job_token_scope_path, user)

        expect(response).to have_gitlab_http_status(:forbidden)
      end
    end

    context 'when authenticated user as non-project member' do
      let_it_be(:non_project_member) { user }

      it 'returns not_found and no ci cd settings of job token' do
        get api(get_job_token_scope_path, non_project_member)

        expect(response).to have_gitlab_http_status(:not_found)
      end
    end
  end
end
