# frozen_string_literal: true

require 'spec_helper'

RSpec.describe API::ProjectJobTokenScope, feature_category: :secrets_management do
  describe 'GET /projects/:id/job_token_scope' do
    let(:api_path) { "/projects/#{project.id}/job_token_scope" }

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

    context 'when unauthenticated user (invalid auth credentials) as project member (maintainer)' do
      let_it_be(:project) { create(:project) }
      let_it_be(:user) { create(:user) }

      let(:invalid_personal_access_token) { build(:personal_access_token, user: user) }

      before_all { project.add_maintainer(user) }

      it 'returns unauthorized and blank response' do
        get api(api_path, user, personal_access_token: invalid_personal_access_token)

        expect(response).to have_gitlab_http_status(:unauthorized)
      end
    end

    [
      :maintainer,
      :owner
    ].each do |project_member_role|
      context "when authorized user as project member (#{project_member_role})" do
        let_it_be(:project) { create(:project) }
        let_it_be(:user) { create(:user) }

        before_all { project.add_role(user, project_member_role) }

        it 'returns ci cd settings for job token scope' do
          get api(api_path, user)

          expect(response).to have_gitlab_http_status(:ok)
          expect(json_response).to include(
            "inbound_enabled" => true,
            "outbound_enabled" => false
          )
        end

        it 'returns the correct ci cd settings for job token scope after change' do
          project.reload.update!(ci_inbound_job_token_scope_enabled: false)

          get api(api_path, user)

          expect(response).to have_gitlab_http_status(:ok)
          expect(json_response).to include(
            "inbound_enabled" => false,
            "outbound_enabled" => false
          )
        end
      end
    end
    [
      :developer,
      :guest,
      :reporter
    ].each do |project_member_role|
      context "when unauthorized user as project member (#{project_member_role})" do
        let_it_be(:project) { create(:project) }
        let_it_be(:user) { create(:user) }

        before_all { project.add_role(user, project_member_role) }

        it 'returns forbidden and no ci cd settings' do
          get api(api_path, user)

          expect(response).to have_gitlab_http_status(:forbidden)
          expect(json_response).not_to include("inbound_enabled", "outbound_enabled")
        end
      end
    end

    context 'when unauthorized user accessing public project' do
      let_it_be(:project) { create(:project, :public) }
      let_it_be(:user) { create(:user) }

      it 'returns not_found and no ci cd settings of job token' do
        get api(api_path, user)

        expect(response).to have_gitlab_http_status(:forbidden)
      end
    end

    context 'when authenticated user as non-project member' do
      let_it_be(:project) { create(:project) }
      let_it_be(:non_project_member) { create(:user) }

      it 'returns not_found and no ci cd settings of job token' do
        get api(api_path, non_project_member)

        expect(response).to have_gitlab_http_status(:not_found)
      end
    end
  end
end
