# frozen_string_literal: true

require 'spec_helper'

RSpec.describe EnforcesStepUpAuthentication, feature_category: :system_access do
  include AdminModeHelper

  controller(ApplicationController) do
    include EnforcesStepUpAuthentication

    def index
      head :ok
    end
  end

  let_it_be(:user) { create(:admin) }

  subject do
    get :index
    response
  end

  before do
    sign_in(user)
  end

  shared_examples 'passing check for step up authentication' do
    it { is_expected.to have_gitlab_http_status(:ok) }
  end

  shared_examples 'redirecting to new_admin_session_path' do
    it { is_expected.to redirect_to(new_admin_session_path) }

    it 'disables admin mode' do
      current_user_mode = instance_double(Gitlab::Auth::CurrentUserMode, admin_mode?: true, disable_admin_mode!: true)
      allow(controller).to receive(:current_user_mode).and_return(current_user_mode)
      expect(current_user_mode).to receive(:disable_admin_mode!)

      subject
    end

    context 'when feature flag :omniauth_step_up_auth_for_admin_mode is disabled' do
      before do
        stub_feature_flags(omniauth_step_up_auth_for_admin_mode: false)
      end

      it_behaves_like 'passing check for step up authentication'
    end
  end

  shared_examples 'redirecting to new_admin_session_path with notice "step-up auth required"' do
    it_behaves_like 'redirecting to new_admin_session_path'

    it 'sets the flash notice for expired step-up auth session' do
      subject

      expect(flash[:notice]).to eq('Step-up auth not successful')
    end
  end

  shared_examples 'redirecting to new_admin_session_path with notice "step-up auth expiration"' do
    it_behaves_like 'redirecting to new_admin_session_path'

    it 'sets the flash notice for expired step-up auth session' do
      subject

      expect(flash[:notice]).to eq('Step-up authentication session has expired. Please authenticate again.')
    end
  end

  describe '#enforce_step_up_authentication' do
    using RSpec::Parameterized::TableSyntax

    let(:provider_without_step_up_auth) { GitlabSettings::Options.new(name: 'google_oauth2') }
    let(:provider_with_step_up_auth) do
      GitlabSettings::Options.new(
        name: 'openid_connect',
        step_up_auth: {
          admin_mode: {
            id_token: {
              required: {
                acr: 'gold'
              }
            }
          }
        }
      )
    end

    let(:step_up_oidc_provider_2) do
      GitlabSettings::Options.new(
        name: 'openid_connect_2',
        step_up_auth: {
          admin_mode: {
            id_token: {
              required: {
                acr: 'gold'
              }
            }
          }
        }
      )
    end

    let(:step_up_session_succeeded) do
      { 'openid_connect' => { 'admin_mode' => { 'state' => 'succeeded' } } }
    end

    let(:step_up_session_succeeded_for_undefined_provider) do
      { 'undefined_provider' => { 'admin_mode' => { 'state' => 'succeeded' } } }
    end

    let(:step_up_session_succeeded_and_not_expired) do
      {
        'openid_connect' => {
          'admin_mode' => {
            'state' => 'succeeded',
            'exp_timestamp' => 1.minute.from_now.to_i,
            'session_expires_at' => 1.minute.from_now.iso8601
          }
        }
      }
    end

    let(:step_up_session_succeeded_and_expired) do
      {
        'openid_connect' => {
          'admin_mode' => {
            'state' => 'succeeded',
            'exp_timestamp' => 1.minute.ago.to_i,
            'session_expires_at' => 1.minute.ago.iso8601
          }
        }
      }
    end

    let(:step_up_session_failed) { { 'openid_connect' => { 'admin_mode' => { 'state' => 'failed' } } } }
    let(:step_up_session_expired) do
      {
        'openid_connect' => {
          'admin_mode' => {
            'state' => 'expired',
            'exp_timestamp' => 1.minute.ago.to_i,
            'session_expires_at' => 1.minute.ago.iso8601
          }
        }
      }
    end

    let(:step_up_session_with_multiple_providers) do
      {
        'openid_connect' => { 'admin_mode' => { 'state' => 'expired' } },
        'openid_connect_2' => { 'admin_mode' => { 'state' => 'succeeded' } }
      }
    end

    let(:step_up_session_with_multiple_providers_one_succeeded) do
      {
        'openid_connect' => { 'admin_mode' => { 'state' => 'expired' } },
        'openid_connect_2' => { 'admin_mode' => { 'state' => 'succeeded',
                                                  'exp_timestamp' => 1.minute.from_now.to_i,
                                                  'session_expires_at' => 1.minute.from_now.iso8601 } }
      }
    end

    let(:step_up_session_with_multiple_providers_and_expired) do
      {
        'openid_connect' => { 'admin_mode' => { 'state' => 'expired' } },
        'openid_connect_2' => { 'admin_mode' => { 'state' => 'succeeded',
                                                  'exp_timestamp' => 1.minute.ago.to_i,
                                                  'session_expires_at' => 1.minute.ago.iso8601 } }
      }
    end

    before do
      stub_omniauth_setting(enabled: true, providers: oauth_providers)
      allow(Devise).to receive_messages(omniauth_providers: oauth_providers.map(&:name))

      session.merge!(omniauth_step_up_auth: step_up_auth_session)
    end

    # rubocop:disable Layout/LineLength -- Avoid formatting table to keep oneline table syntax
    where(:oauth_providers, :step_up_auth_session, :expected_examples) do
      []                                                                      | nil                                                         | 'passing check for step up authentication'
      []                                                                      | ref(:step_up_session_succeeded)                             | 'passing check for step up authentication'
      []                                                                      | ref(:step_up_session_failed)                                | 'passing check for step up authentication'
      [ref(:provider_without_step_up_auth)]                                   | nil                                                         | 'passing check for step up authentication'

      [ref(:provider_with_step_up_auth), ref(:provider_without_step_up_auth)] | nil                                                         | 'redirecting to new_admin_session_path with notice "step-up auth required"'
      [ref(:provider_with_step_up_auth)]                                      | ref(:step_up_session_succeeded)                             | 'passing check for step up authentication'
      [ref(:provider_with_step_up_auth)]                                      | ref(:step_up_session_succeeded_and_not_expired)             | 'passing check for step up authentication'
      [ref(:provider_with_step_up_auth)]                                      | ref(:step_up_session_succeeded_and_expired)                 | 'redirecting to new_admin_session_path with notice "step-up auth expiration"'
      [ref(:provider_with_step_up_auth)]                                      | ref(:step_up_session_failed)                                | 'redirecting to new_admin_session_path with notice "step-up auth required"'
      [ref(:provider_with_step_up_auth)]                                      | ref(:step_up_session_expired)                               | 'redirecting to new_admin_session_path with notice "step-up auth expiration"'

      # The following test case occurs e.g. when the session includes a provider that used to have step-up authentication configured.
      [ref(:provider_with_step_up_auth)]                                      | ref(:step_up_session_succeeded_for_undefined_provider)      | 'redirecting to new_admin_session_path with notice "step-up auth required"'

      # The following test cases check for multiple providers in the session
      [ref(:provider_with_step_up_auth), ref(:step_up_oidc_provider_2)]       | ref(:step_up_session_with_multiple_providers)               | 'passing check for step up authentication'
      [ref(:provider_with_step_up_auth), ref(:step_up_oidc_provider_2)]       | ref(:step_up_session_with_multiple_providers_one_succeeded) | 'passing check for step up authentication'
      [ref(:provider_with_step_up_auth), ref(:step_up_oidc_provider_2)]       | ref(:step_up_session_with_multiple_providers_and_expired)   | 'redirecting to new_admin_session_path with notice "step-up auth expiration"'
    end
    # rubocop:enable Layout/LineLength

    with_them do
      it_behaves_like params[:expected_examples]
    end
  end
end
