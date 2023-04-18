# frozen_string_literal: true

module API
  class ProjectJobTokenScope < ::API::Base
    before { authenticate! }

    # helpers ::API::Helpers::JobTokenScope

    feature_category :projects
    urgency :low

    # helpers do
    # end

    resource :projects, requirements: API::NAMESPACE_OR_PROJECT_REQUIREMENTS do
      desc 'Get settings `inbound_enabled` and `outbound_enabled` (no allowlists because it needs pagination)'
      get ':id/job_token_scope' do
        present user_project, with: Entities::ProjectJobTokenScope
      end
    end
  end
end
