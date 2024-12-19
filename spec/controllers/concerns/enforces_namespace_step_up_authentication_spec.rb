# frozen_string_literal: true

require 'spec_helper'

RSpec.describe EnforcesNamespaceStepUpAuthentication, feature_category: :system_access do
  controller(ApplicationController) do
    include EnforcesNamespaceStepUpAuthentication

    before_action do
      namespace = Namespace.find_by(id: params[:namespace_id])
      enforce_step_up_auth_for(namespace)
    end

    def index
      head :ok
    end
  end

  let_it_be(:user) { create(:user) }
  let_it_be_with_reload(:group) { create(:group) }
  let_it_be(:project) { create(:project, group: group) }

  subject do
    get :index, params: { namespace_id: namespace&.id }
    response
  end

  before do
    sign_in(user)
  end

  shared_examples 'passing check for step up authentication' do
    it { is_expected.to have_gitlab_http_status(:ok) }
  end

  shared_examples 'redirecting to new_group_step_up_auth_path' do
    it { is_expected.to redirect_to(new_group_step_up_auth_path(namespace)) }

    context 'when feature flag :omniauth_step_up_auth_for_namespace is disabled' do
      before do
        stub_feature_flags(omniauth_step_up_auth_for_namespace: false)
      end

      it_behaves_like 'passing check for step up authentication'
    end
  end

  describe '#enforce_step_up_auth_for' do
    using RSpec::Parameterized::TableSyntax

    let(:provider_without_step_up_auth) { GitlabSettings::Options.new(name: 'google_oauth2') }
    let(:provider_with_step_up_auth) do
      GitlabSettings::Options.new(
        name: 'openid_connect',
        step_up_auth: {
          namespace: {
            id_token: {
              required: {
                acr: 'gold'
              }
            }
          }
        }
      )
    end

    let(:step_up_auth_session_succeeded) do
      { 'openid_connect' => { 'namespace' => { 'state' => 'succeeded' } } }
    end

    let(:step_up_auth_session_failed) do
      { 'openid_connect' => { 'namespace' => { 'state' => 'rejected' } } }
    end

    before do
      stub_omniauth_setting(enabled: true, providers: oauth_providers)

      session[:omniauth_step_up_auth] = step_up_auth_session

      group.namespace_settings.update!(step_up_auth_required_oauth_provider: namespace_step_up_provider)
    end

    # rubocop:disable Layout/LineLength -- Avoid formatting table to keep oneline table syntax
    where(:namespace, :oauth_providers, :step_up_auth_session, :namespace_step_up_provider, :expected_examples) do
      ref(:group) | []                                                                      | nil                                  | nil              | 'passing check for step up authentication'
      ref(:group) | []                                                                      | ref(:step_up_auth_session_succeeded) | nil              | 'passing check for step up authentication'
      ref(:group) | []                                                                      | ref(:step_up_auth_session_failed)    | nil              | 'passing check for step up authentication'
      ref(:group) | [ref(:provider_without_step_up_auth)]                                   | nil                                  | nil              | 'passing check for step up authentication'

      ref(:group) | [ref(:provider_with_step_up_auth), ref(:provider_without_step_up_auth)] | nil                                  | 'openid_connect' | 'redirecting to new_group_step_up_auth_path'
      ref(:group) | [ref(:provider_with_step_up_auth)]                                      | nil                                  | 'openid_connect' | 'redirecting to new_group_step_up_auth_path'
      ref(:group) | [ref(:provider_with_step_up_auth)]                                      | ref(:step_up_auth_session_succeeded) | 'openid_connect' | 'passing check for step up authentication'
      ref(:group) | [ref(:provider_with_step_up_auth)]                                      | ref(:step_up_auth_session_failed)    | 'openid_connect' | 'redirecting to new_group_step_up_auth_path'

      nil | []                                                                              | nil                                  | nil              | 'passing check for step up authentication'
      nil | [ref(:provider_with_step_up_auth)]                                              | nil                                  | 'openid_connect' | 'passing check for step up authentication'
      nil | [ref(:provider_with_step_up_auth)]                                              | ref(:step_up_auth_session_succeeded) | 'openid_connect' | 'passing check for step up authentication'
      nil | [ref(:provider_with_step_up_auth)]                                              | ref(:step_up_auth_session_failed)    | 'openid_connect' | 'passing check for step up authentication'
    end
    # rubocop:enable Layout/LineLength

    with_them do
      it_behaves_like params[:expected_examples]
    end
  end
end
