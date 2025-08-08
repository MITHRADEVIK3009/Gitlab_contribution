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

  let_it_be(:user) { create(:user) }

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

    it 'sets flash notice' do
      subject

      expect(flash[:notice]).to include 'Step-up authentication failed.'
    end

    context 'when feature flag :omniauth_step_up_auth_for_admin_mode is disabled' do
      before do
        stub_feature_flags(omniauth_step_up_auth_for_admin_mode: false)
      end

      it_behaves_like 'passing check for step up authentication'
    end
  end

  shared_examples 'redirecting to new_admin_session_path with documentation link in notice' do
    it_behaves_like 'redirecting to new_admin_session_path'

    it 'includes documenetation link in flash notice' do
      subject

      expect(flash[:notice]).to include 'Step-up authentication failed. Learn more about authentication requirements:'
      expect(flash[:notice]).to include example_doc_link
    end
  end

  describe '#enforce_step_up_authentication' do
    using RSpec::Parameterized::TableSyntax

    let(:example_doc_link) { 'https://example.com/company-internal-docs-for-step-up-auth' }

    let(:provider_oidc_no_step_up) { GitlabSettings::Options.new(name: 'oidc_no_step_up') }
    let(:provider_oidc) do
      GitlabSettings::Options.new(
        name: 'oidc',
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

    let(:provider_oidc_and_doc_link) do
      GitlabSettings::Options.new(
        name: 'oidc_and_doc_link',
        step_up_auth: {
          admin_mode: {
            documentation_link: example_doc_link,
            id_token: {
              required: {
                acr: 'gold'
              }
            }
          }
        }
      )
    end

    let(:session_oidc_succeeded) do
      { 'oidc' => { 'admin_mode' => { 'state' => 'succeeded' } } }
    end

    let(:session_oidc_failed) do
      { 'oidc' => { 'admin_mode' => { 'state' => 'failed' } } }
    end

    let(:session_oidc_and_doc_link_failed) do
      { 'oidc_and_doc_link' => { 'admin_mode' => { 'state' => 'failed' } } }
    end

    before do
      stub_omniauth_setting(enabled: true, providers: oauth_providers)
      allow(Devise).to receive(:omniauth_providers).and_return(oauth_providers.map(&:name))

      session.merge!(omniauth_step_up_auth: step_up_auth_session)
    end

    # rubocop:disable Layout/LineLength -- Avoid formatting table to keep oneline table syntax
    where(:oauth_providers, :step_up_auth_session, :expected_examples) do
      []                                                                                      | nil                                                                  | 'passing check for step up authentication'
      []                                                                                      | ref(:session_oidc_succeeded)                                         | 'passing check for step up authentication'
      []                                                                                      | ref(:session_oidc_failed)                                            | 'passing check for step up authentication'
      [ref(:provider_oidc_no_step_up)]                                                        | nil                                                                  | 'passing check for step up authentication'

      [ref(:provider_oidc), ref(:provider_oidc_no_step_up)]                                   | nil                                                                  | 'redirecting to new_admin_session_path'
      [ref(:provider_oidc), ref(:provider_oidc_and_doc_link), ref(:provider_oidc_no_step_up)] | ref(:session_oidc_and_doc_link_failed)                               | 'redirecting to new_admin_session_path with documentation link in notice'
      [ref(:provider_oidc), ref(:provider_oidc_and_doc_link)]                                 | lazy { session_oidc_failed.merge(session_oidc_and_doc_link_failed) } | 'redirecting to new_admin_session_path with documentation link in notice'
      [ref(:provider_oidc)]                                                                   | ref(:session_oidc_succeeded)                                         | 'passing check for step up authentication'
      [ref(:provider_oidc)]                                                                   | ref(:session_oidc_failed)                                            | 'redirecting to new_admin_session_path'
    end
    # rubocop:enable Layout/LineLength

    with_them do
      it_behaves_like params[:expected_examples]
    end
  end

  describe '#handle_failed_authentication' do
    let(:controller_instance) { controller }

    before do
      allow(controller_instance).to receive(:redirect_to)
      allow(controller_instance).to receive_messages(
        current_user_mode: instance_double(Gitlab::Auth::CurrentUserMode, admin_mode?: true,
          disable_admin_mode!: true), new_admin_session_path: '/admin/session/new')
    end

    context 'with step-up auth enabled providers' do
      before do
        allow(Gitlab::Auth::OAuth::Provider).to receive(:providers).and_return(%w[openid_connect saml])
        allow(::Gitlab::Auth::Oidc::StepUpAuthentication).to receive(:enabled_for_provider?)
          .with(provider_name: 'openid_connect', scope: 'admin_mode').and_return(true)
        allow(::Gitlab::Auth::Oidc::StepUpAuthentication).to receive(:enabled_for_provider?)
          .with(provider_name: 'saml', scope: 'admin_mode').and_return(false)
      end

      it 'shows documentation links for all step-up auth enabled providers' do
        allow(::Gitlab::Auth::Oidc::StepUpAuthentication)
          .to receive(:documentation_link_for_provider)
          .with('openid_connect', 'admin_mode')
          .and_return('https://company.internal/oidc-help')
        allow(::Gitlab::Auth::Oidc::StepUpAuthentication)
          .to receive(:valid_documentation_url?)
          .with('https://company.internal/oidc-help')
          .and_return(true)
        allow(::Gitlab::Auth::OAuth::Provider)
          .to receive(:label_for)
          .with('openid_connect')
          .and_return('OpenID Connect')

        expect(controller_instance).to receive(:redirect_to).with(
          '/admin/session/new',
          hash_including(:notice)
        ) do |_, options|
          notice_content = options[:notice].to_s
          expect(notice_content).to include('Learn more about OpenID Connect authentication requirements')
          expect(notice_content).to include('https://company.internal/oidc-help')
          expect(notice_content).to include('target="_blank"')
          expect(notice_content).to include('rel="noopener noreferrer"')
          expect(notice_content).to include('class="gl-link"')
        end

        controller_instance.send(:handle_failed_authentication)
      end

      it 'handles case when no providers have documentation links' do
        allow(::Gitlab::Auth::Oidc::StepUpAuthentication)
          .to receive(:documentation_link_for_provider)
          .with('openid_connect', 'admin_mode')
          .and_return(nil)

        expect(controller_instance).to receive(:redirect_to).with(
          '/admin/session/new',
          notice: s_('AdminMode|Step-up authentication not successful')
        )

        controller_instance.send(:handle_failed_authentication)
      end

      it 'handles case when documentation link exists but is invalid' do
        allow(::Gitlab::Auth::Oidc::StepUpAuthentication)
          .to receive(:documentation_link_for_provider)
          .with('openid_connect', 'admin_mode')
          .and_return('javascript:alert(1)')
        allow(::Gitlab::Auth::Oidc::StepUpAuthentication)
          .to receive(:valid_documentation_url?)
          .with('javascript:alert(1)')
          .and_return(false)

        expect(controller_instance).to receive(:redirect_to).with(
          '/admin/session/new',
          notice: s_('AdminMode|Step-up authentication not successful')
        )

        controller_instance.send(:handle_failed_authentication)
      end
    end

    context 'with multiple providers having documentation links' do
      before do
        allow(Gitlab::Auth::OAuth::Provider).to receive(:providers).and_return(%w[openid_connect saml])
        allow(::Gitlab::Auth::Oidc::StepUpAuthentication).to receive(:enabled_for_provider?)
          .and_return(true)
        allow(::Gitlab::Auth::OAuth::Provider)
          .to receive(:label_for)
          .with('openid_connect')
          .and_return('OpenID Connect')
        allow(::Gitlab::Auth::OAuth::Provider)
          .to receive(:label_for)
          .with('saml')
          .and_return('SAML')
      end

      it 'displays links in list format when multiple providers have documentation links' do
        allow(::Gitlab::Auth::Oidc::StepUpAuthentication)
          .to receive(:documentation_link_for_provider)
          .with('openid_connect', 'admin_mode')
          .and_return('https://company.internal/oidc-help')
        allow(::Gitlab::Auth::Oidc::StepUpAuthentication)
          .to receive(:documentation_link_for_provider)
          .with('saml', 'admin_mode')
          .and_return('https://company.internal/saml-help')
        allow(::Gitlab::Auth::Oidc::StepUpAuthentication)
          .to receive(:valid_documentation_url?)
          .and_return(true)

        expect(controller_instance).to receive(:redirect_to).with(
          '/admin/session/new',
          hash_including(:notice)
        ) do |_, options|
          notice_content = options[:notice].to_s
          expect(notice_content).to include('Learn more about authentication requirements: ')
          # Links should be inline with "and" separator
          expect(notice_content).to include('OpenID Connect')
          expect(notice_content).to include(' and ')
          expect(notice_content).to include('SAML')
          expect(notice_content).to include('https://company.internal/oidc-help')
          expect(notice_content).to include('https://company.internal/saml-help')
        end

        controller_instance.send(:handle_failed_authentication)
      end
    end

    context 'with documentation link security' do
      before do
        allow(Gitlab::Auth::OAuth::Provider).to receive(:providers).and_return(['openid_connect'])
        allow(::Gitlab::Auth::Oidc::StepUpAuthentication).to receive(:enabled_for_provider?)
          .and_return(true)
        allow(::Gitlab::Auth::OAuth::Provider).to receive(:label_for).and_return('OpenID Connect')
      end

      it 'validates documentation URLs before including in notice' do
        allow(::Gitlab::Auth::Oidc::StepUpAuthentication)
          .to receive(:documentation_link_for_provider)
          .with('openid_connect', 'admin_mode')
          .and_return('javascript:alert(1)')
        allow(::Gitlab::Auth::Oidc::StepUpAuthentication)
          .to receive(:valid_documentation_url?)
          .with('javascript:alert(1)')
          .and_return(false)

        expect(controller_instance).to receive(:redirect_to).with(
          '/admin/session/new',
          hash_including(:notice)
        ) do |_, options|
          notice_content = options[:notice].to_s
          expect(notice_content).not_to include('javascript:')
          expect(notice_content).to eq(s_('AdminMode|Step-up authentication not successful'))
        end

        controller_instance.send(:handle_failed_authentication)
      end

      it 'uses safe HTML generation for documentation links' do
        allow(::Gitlab::Auth::Oidc::StepUpAuthentication)
          .to receive(:documentation_link_for_provider)
          .with('openid_connect', 'admin_mode')
          .and_return('https://safe.example.com/help')
        allow(::Gitlab::Auth::Oidc::StepUpAuthentication)
          .to receive(:valid_documentation_url?)
          .with('https://safe.example.com/help')
          .and_return(true)

        # Test that the notice content includes HTML with security attributes
        expect(controller_instance).to receive(:redirect_to).with(
          '/admin/session/new',
          hash_including(:notice)
        ) do |_, options|
          notice_content = options[:notice].to_s
          expect(notice_content).to include('https://safe.example.com/help')
          expect(notice_content).to include('target="_blank"')
          expect(notice_content).to include('rel="noopener noreferrer"')
          expect(notice_content).to include('class="gl-link"')
        end

        controller_instance.send(:handle_failed_authentication)
      end
    end

    context 'with backward compatibility' do
      it 'preserves existing behavior when step-up auth is disabled' do
        stub_feature_flags(omniauth_step_up_auth_for_admin_mode: false)

        expect(controller_instance).to receive(:redirect_to).with(
          '/admin/session/new',
          notice: s_('AdminMode|Step-up authentication not successful')
        )

        controller_instance.send(:handle_failed_authentication)
      end

      it 'preserves admin mode disable functionality' do
        allow(Gitlab::Auth::OAuth::Provider).to receive(:providers).and_return([])

        expect(controller_instance.current_user_mode).to receive(:disable_admin_mode!)

        controller_instance.send(:handle_failed_authentication)
      end
    end
  end
end
