# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Groups::ApplicationController, feature_category: :groups_and_projects do
  let_it_be(:user) { create(:user) }
  let_it_be_with_reload(:group) { create(:group) }

  describe '#respond_to_missing?' do
    it 'returns true if the method matches the name structure' do
      expect(controller.respond_to?(:authorize_read_usage_quotas!)).to eq(true)
    end

    it 'returns false if the method does not match the name structure' do
      expect(controller.respond_to?(:does_not_exist)).to eq(false)
    end
  end

  describe '#method_missing' do
    controller do
      before_action :authorize_read_usage_quotas!

      def index
        head :ok
      end
    end

    it 'calls authorize_action! with the policy and renders not_found when user not authorized' do
      group.add_maintainer(user)
      sign_in(user)
      get :index, params: { group_id: group.to_param }

      expect(response).to have_gitlab_http_status(:not_found)
      expect(response.headers['X-GitLab-Custom-Error']).to eq '1'
    end

    it 'calls authorize_action! with the policy and renders OK when user is authorized' do
      group.add_owner(user)
      sign_in(user)
      get :index, params: { group_id: group.to_param }

      expect(response).to have_gitlab_http_status(:ok)
    end
  end

  context 'for step-up auth' do
    using RSpec::Parameterized::TableSyntax

    controller do
      before_action :authenticate_user!

      def any_action
        head :ok
      end
    end

    let(:oidc_step_up_auth_provider_config) do
      GitlabSettings::Options.new(
        name: "openid_connect",
        step_up_auth: {
          namespace: {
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

    let(:oauth_session_step_up_succeeded) do
      { 'omniauth_step_up_auth' => {
        oidc_step_up_auth_provider_name => { 'namespace' => { 'state' => 'succeeded' } }
      } }
    end

    let(:oauth_session_step_up_rejected) do
      { 'omniauth_step_up_auth' => { oidc_step_up_auth_provider_name => { 'namespace' => { 'state' => 'rejected' } } } }
    end

    before do
      routes.draw { get 'any_action' => 'groups/application#any_action' }

      stub_omniauth_setting(enabled: true, providers: [oidc_step_up_auth_provider_config])

      group.namespace_settings.update!(step_up_auth_required_oauth_provider: step_up_auth_required_oauth_provider)

      sign_in(user)
    end

    subject { get :any_action, params: { group_id: group.to_param }, session: oauth_session_data }

    shared_examples 'passing step-up authentication' do
      it { is_expected.to have_gitlab_http_status(:ok) }

      it_behaves_like 'skipping step-up authentication when feature flag disabled'
    end

    shared_examples 'blocking step-up authentication and redirecting' do
      it { is_expected.to redirect_to(new_group_step_up_auth_path(group)) }

      it_behaves_like 'skipping step-up authentication when feature flag disabled'
    end

    shared_examples 'skipping step-up authentication when feature flag disabled' do
      before do
        stub_feature_flags(omniauth_step_up_auth_for_namespace: false)
      end

      it { is_expected.to have_gitlab_http_status(:ok) }
    end

    # rubocop:disable Layout/LineLength -- Acoid formatting to keep one-line table syntax
    where(:step_up_auth_required_oauth_provider, :oauth_session_data, :expected_shared_example) do
      nil                                   | ref(:oauth_session_step_up_succeeded) | 'passing step-up authentication'
      nil                                   | nil                                   | 'passing step-up authentication'
      nil                                   | ref(:oauth_session_step_up_rejected)  | 'passing step-up authentication'
      ref(:oidc_step_up_auth_provider_name) | ref(:oauth_session_step_up_succeeded) | 'passing step-up authentication'
      ref(:oidc_step_up_auth_provider_name) | nil                                   | 'blocking step-up authentication and redirecting'
      ref(:oidc_step_up_auth_provider_name) | ref(:oauth_session_step_up_rejected)  | 'blocking step-up authentication and redirecting'
    end
    # rubocop:enable Layout/LineLength

    with_them do
      include_examples params[:expected_shared_example]
    end
  end
end
