# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Projects::ApplicationController, feature_category: :groups_and_projects do
  controller do
    before_action :authenticate_user!

    def any_action
      head :ok
    end
  end

  before do
    routes.draw { get 'any_action' => 'projects/application#any_action' }
  end

  subject do
    get :any_action, params: { namespace_id: project.namespace.to_param, project_id: project.to_param }
  end

  context 'for step-up auth' do
    let(:oidc_step_up_auth_provider_config) do
      GitlabSettings::Options.new(
        name: "openid_connect",
        step_up_auth: {
          group_scope: {
            id_token: {
              required: { acr: 'gold' }
            }
          }
        }
      )
    end

    let(:oidc_step_up_auth_provider_name) do
      oidc_step_up_auth_provider_config.name
    end

    before do
      stub_omniauth_setting(enabled: true, providers: [oidc_step_up_auth_provider_config])
    end

    shared_examples 'different step-up authentication scenarios' do
      using RSpec::Parameterized::TableSyntax

      let(:oauth_session_step_up_authenticated) do
        { omniauth_step_up_auth: { oidc_step_up_auth_provider_name => { group_scope: { state: :authenticated } } } }
      end

      let(:oauth_session_step_up_rejected) do
        { omniauth_step_up_auth: { oidc_step_up_auth_provider_name => { group_scope: { state: :rejected } } } }
      end

      subject do
        get :any_action, params: { namespace_id: project.namespace.to_param, project_id: project.to_param },
          session: oauth_session_data
      end

      before do
        project.namespace
               .namespace_settings
               .update!(step_up_auth_required_oauth_provider: step_up_auth_required_oauth_provider)

        sign_in(user)
      end

      # rubocop:disable Layout/LineLength -- Acoid formatting to keep one-line table syntax
      where(:step_up_auth_required_oauth_provider, :oauth_session_data, :expected_shared_example) do
        nil                                   | ref(:oauth_session_step_up_authenticated) | 'passing step-up authentication'
        nil                                   | nil                                       | 'passing step-up authentication'
        nil                                   | ref(:oauth_session_step_up_rejected)      | 'passing step-up authentication'
        ref(:oidc_step_up_auth_provider_name) | ref(:oauth_session_step_up_authenticated) | 'passing step-up authentication'
        ref(:oidc_step_up_auth_provider_name) | nil                                       | 'blocking step-up authentication and redirecting'
        ref(:oidc_step_up_auth_provider_name) | ref(:oauth_session_step_up_rejected)      | 'blocking step-up authentication and redirecting'
      end
      # rubocop:enable Layout/LineLength

      with_them do
        include_examples params[:expected_shared_example]
      end
    end

    shared_examples 'passing step-up authentication' do
      it { is_expected.to have_gitlab_http_status(:ok) }

      it_behaves_like 'skipping step-up authentication when feature flag disabled'
    end

    shared_examples 'blocking step-up authentication and redirecting' do
      it { is_expected.to redirect_to(new_group_step_up_auth_path(project.namespace)) }

      it_behaves_like 'skipping step-up authentication when feature flag disabled'
    end

    shared_examples 'skipping step-up authentication when feature flag disabled' do
      before do
        stub_feature_flags(step_up_auth_namespace: false)
      end

      it { is_expected.to have_gitlab_http_status(:ok) }
    end

    context 'for project in group' do
      let_it_be_with_reload(:project) { create(:project, :in_group) }
      let_it_be(:user) { create(:user, owner_of: [project]) }

      it_behaves_like 'different step-up authentication scenarios'
    end

    context 'for project in user namespace' do
      let_it_be_with_reload(:project) { create(:project, :with_namespace_settings) }
      let_it_be(:user) { project.owner }

      it_behaves_like 'different step-up authentication scenarios'
    end

    context 'when project user namespace has no namespace settings' do
      let_it_be_with_reload(:project) { create(:project) }
      let_it_be(:user) { project.owner }

      before do
        project.namespace.namespace_settings&.destroy!

        sign_in(user)
      end

      it_behaves_like 'passing step-up authentication'
    end
  end
end
