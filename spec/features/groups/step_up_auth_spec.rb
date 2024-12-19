# frozen_string_literal: true

require 'spec_helper'

RSpec.describe 'Group step-up authentication', :with_current_organization, :js, feature_category: :system_access do
  let_it_be(:provider_oidc_extern_uid) { 'oidc_user_uid' }
  let_it_be(:provider_oidc) { 'openid_connect' }
  let_it_be_with_reload(:group) { create(:group) }

  let_it_be(:user) do
    create(:omniauth_user,
      password_automatically_set: false,
      extern_uid: provider_oidc_extern_uid,
      provider: provider_oidc,
      developer_of: group
    )
  end

  let(:provider_oidc_config_with_step_up_auth) do
    GitlabSettings::Options.new(
      name: provider_oidc,
      step_up_auth: {
        namespace: {
          id_token: {
            required: { acr: 'gold' }
          }
        }
      }
    )
  end

  let(:provider_oidc_config_without_step_up_auth) do
    GitlabSettings::Options.new(name: provider_oidc)
  end

  let(:additional_info_rejected_step_up_auth) { { extra: { raw_info: { acr: 'bronze' } } } }
  let(:additional_info_success_step_up_auth) { { extra: { raw_info: { acr: 'gold' } } } }

  around do |example|
    with_omniauth_full_host { example.run }
  end

  context 'when group requires step-up authentication' do
    before do
      stub_omniauth_setting(enabled: true, auto_link_user: true, providers: [provider_oidc_config_with_step_up_auth])

      group.namespace_settings.update!(step_up_auth_required_oauth_provider: provider_oidc)

      sign_in(user)
    end

    context 'when step-up auth conditions are fulfilled' do
      it 'user can access group page successfully after step-up auth' do
        # First visit should redirect to step-up auth
        visit group_path(group)
        expect(page).to have_current_path(new_group_step_up_auth_path(group))

        # Perform successful step-up auth
        gitlab_group_step_up_auth_sign_in_via(provider_oidc, user, provider_oidc_extern_uid,
          additional_info: additional_info_success_step_up_auth)

        # Should now be able to access the group page
        visit group_path(group)
        expect(page).to have_current_path(group_path(group))
        expect(page).to have_content(group.name)
      end

      it 'user can navigate to group settings after successful step-up auth' do
        # Perform successful step-up auth
        visit group_path(group)
        gitlab_group_step_up_auth_sign_in_via(provider_oidc, user, provider_oidc_extern_uid,
          additional_info: additional_info_success_step_up_auth)

        # Navigate to different group pages
        visit group_path(group)
        expect(page).to have_current_path(group_path(group))

        visit edit_group_path(group)
        expect(page).to have_current_path(edit_group_path(group))

        visit issues_group_path(group)
        expect(page).to have_current_path(issues_group_path(group))
      end

      it 'user can navigate in and out of the group scope' do
        # Perform successful step-up auth
        visit group_path(group)
        gitlab_group_step_up_auth_sign_in_via(provider_oidc, user, provider_oidc_extern_uid,
          additional_info: additional_info_success_step_up_auth)

        # Visit group page
        visit group_path(group)
        expect(page).to have_current_path(group_path(group))

        # Navigate away and back to group
        visit root_path
        expect(page).to have_current_path(root_path)

        visit group_path(group)
        expect(page).to have_current_path(group_path(group))
        expect(page).not_to have_current_path(new_group_step_up_auth_path(group))
      end
    end

    context 'when feature flag :omniauth_step_up_auth_for_namespace is disabled' do
      before do
        stub_feature_flags(omniauth_step_up_auth_for_namespace: false)
      end

      it 'user can access group without step-up auth' do
        visit group_path(group)

        expect(page).to have_current_path(group_path(group))
        expect(page).to have_content(group.name)
      end
    end

    context 'when step-up auth conditions are not fulfilled' do
      it 'user cannot access group and is redirected back to step-up auth page' do
        # First visit should redirect to step-up auth
        visit group_path(group)
        expect(page).to have_current_path(new_group_step_up_auth_path(group))

        # Perform failed step-up auth
        gitlab_group_step_up_auth_sign_in_via(provider_oidc, user, provider_oidc_extern_uid,
          additional_info: additional_info_rejected_step_up_auth)

        # Should be redirected back to step-up auth page
        expect(page).to have_current_path(new_group_step_up_auth_path(group))
      end

      it 'user can retry step-up auth after initial failure' do
        visit group_path(group)

        # First attempt - fail
        gitlab_group_step_up_auth_sign_in_via(provider_oidc, user, provider_oidc_extern_uid,
          additional_info: additional_info_rejected_step_up_auth)
        expect(page).to have_current_path(new_group_step_up_auth_path(group))

        # Second attempt - succeed
        gitlab_group_step_up_auth_sign_in_via(provider_oidc, user, provider_oidc_extern_uid,
          additional_info: additional_info_success_step_up_auth)

        # Should now be able to access group, e.g. accessing the group's issues page
        expect(page).to have_current_path(group_path(group))
        expect(page).to have_content(group.name)

        visit issues_group_path(group)
        expect(page).to have_current_path(issues_group_path(group))
      end
    end
  end

  context 'for different initial sign-in methods' do
    shared_examples 'successful group step-up auth process' do
      it 'user can access group after successful step-up auth process' do
        wait_for_requests
        expect(page).to have_current_path(root_path, ignore_query: true)

        # Try to access group - should redirect to step-up auth
        visit group_path(group)
        expect(page).to have_current_path(new_group_step_up_auth_path(group))

        # Then succeed with step-up auth
        gitlab_group_step_up_auth_sign_in_via(provider_oidc, user, provider_oidc_extern_uid,
          additional_info: additional_info_success_step_up_auth)

        # Should now be able to access group
        visit group_path(group)
        expect(page).to have_current_path(group_path(group))
        expect(page).to have_content(group.name)
      end
    end

    before do
      stub_omniauth_setting(enabled: true, auto_link_user: true, providers: [provider_oidc_config_with_step_up_auth])

      group.namespace_settings.update!(step_up_auth_required_oauth_provider: provider_oidc)
    end

    context 'when user signed in initially with username and password' do
      before do
        gitlab_sign_in(user)
      end

      it_behaves_like 'successful group step-up auth process'
    end

    context 'when user signed in initially with same omniauth provider (openid_connect)' do
      before do
        gitlab_sign_in_via(provider_oidc, user, provider_oidc_extern_uid)
      end

      it_behaves_like 'successful group step-up auth process'
    end

    context 'when user signed in initially with another omniauth provider (github)' do
      let(:provider_github) { 'github' }
      let(:provider_github_config) { GitlabSettings::Options.new(name: provider_github) }
      let(:provider_github_extern_uid) { "github_user_uid" }

      before do
        # Add both github and openid_connect identities to user
        user.identities << create(:identity, provider: provider_github, extern_uid: provider_github_extern_uid)

        # Enable both providers
        stub_omniauth_setting(enabled: true, auto_link_user: true, providers: [
          provider_oidc_config_with_step_up_auth,
          provider_github_config
        ])

        gitlab_sign_in_via(provider_github, user, provider_github_extern_uid)
      end

      it_behaves_like 'successful group step-up auth process'
    end
  end

  context 'when group does not require step-up authentication' do
    before do
      stub_omniauth_setting(enabled: true, auto_link_user: true, providers: [provider_oidc_config_without_step_up_auth])

      sign_in(user)
    end

    it 'user can access group directly without step-up auth' do
      visit group_path(group)
      expect(page).to have_current_path(group_path(group))
      expect(page).to have_content(group.name)
    end

    context 'when group has no step_up_auth_required_oauth_provider configured' do
      before do
        group.namespace_settings.update!(step_up_auth_required_oauth_provider: nil)
      end

      it 'user can access group directly' do
        visit group_path(group)
        expect(page).to have_current_path(group_path(group))
        expect(page).to have_content(group.name)
      end
    end
  end

  private

  # Helper method for group step-up authentication
  # This simulates the step-up auth flow for groups
  def gitlab_group_step_up_auth_sign_in_via(provider, user, uid, additional_info: {})
    mock_auth_hash(provider, uid, user.email, additional_info: additional_info)
    click_button Gitlab::Auth::OAuth::Provider.label_for(provider)
  end
end
