# frozen_string_literal: true

require 'spec_helper'

RSpec.describe 'Step-up authentication', :js, feature_category: :shared do
  let_it_be(:extern_uid) { 'my-uid' }
  let_it_be(:provider_oidc) { 'openid_connect' }
  let_it_be(:admin) { create(:omniauth_user, :admin, extern_uid: extern_uid, provider: provider_oidc) }

  let(:provider_oidc_config_with_step_up_auth) do
    GitlabSettings::Options.new(
      name: provider_oidc,
      step_up_auth: {
        admin_mode: {
          id_token: {
            required: { acr: 'gold' }
          }
        }
      }
    )
  end

  let(:additional_info) { { extra: { raw_info: additional_info_extra_raw_info } } }

  around do |example|
    with_omniauth_full_host { example.run }
  end

  context 'for admin mode' do
    before do
      sign_in(admin)

      stub_omniauth_setting(enabled: true, auto_link_user: true, providers: [provider_oidc_config_with_step_up_auth])
    end

    context 'when step-up auth conditions fulfilled' do
      let(:additional_info_extra_raw_info) { { acr: 'gold' } }

      it 'user enters admin mode successfully' do
        gitlab_enable_admin_mode_sign_in_via(provider_oidc, admin, extern_uid, additional_info: additional_info)

        expect(page).to have_current_path admin_root_path, ignore_query: true
        expect(page).to have_content('Admin mode enabled')
      end

      it 'user enters admin mode, leaves admin mode and cannot re-enter admin mode without re-authentication' do
        gitlab_enable_admin_mode_sign_in_via(provider_oidc, admin, extern_uid, additional_info: additional_info)

        expect(page).to have_current_path admin_root_path, ignore_query: true
        expect(page).to have_content('Admin mode enabled')

        # Leave admin mode
        find_by_testid('user-menu-toggle').click
        click_link('Leave Admin Mode', href: destroy_admin_session_path)

        wait_for_requests
        expect(page).to have_text 'Admin mode disabled'

        # Attempt to access the admin area again
        visit admin_root_path

        # Ensure re-authentication is required
        expect(page).to have_current_path new_admin_session_path
        expect(page).to have_content('Re-authentication required')
      end

      it 'user enters admin mode and navigates successfully between non-admin and admin areas' do
        gitlab_enable_admin_mode_sign_in_via(provider_oidc, admin, extern_uid, additional_info: additional_info)

        expect(page).to have_current_path admin_root_path, ignore_query: true
        expect(page).to have_content('Admin mode enabled')

        # Go to non-admin page
        visit root_path
        wait_for_requests
        expect(page).to have_current_path root_path, ignore_query: true

        # Return to admin area
        visit admin_root_path
        wait_for_requests
        expect(page).to have_current_path admin_root_path, ignore_query: true
        expect(page).not_to have_content('Admin mode enabled')
      end

      context 'when feature flag :omniauth_step_up_auth_for_admin_mode is disabled' do
        before do
          stub_feature_flags(omniauth_step_up_auth_for_admin_mode: false)
        end

        it 'user enters admin mode' do
          gitlab_enable_admin_mode_sign_in_via(provider_oidc, admin, extern_uid, additional_info: additional_info)

          expect(page).to have_current_path admin_root_path, ignore_query: true
          expect(page).to have_content('Admin mode enabled')
        end
      end
    end

    context 'when step-up auth conditions not fulfilled' do
      let(:additional_info_extra_raw_info) { { acr: 'bronze' } }

      it 'user cannot enter admin mode and shows correct info message' do
        gitlab_enable_admin_mode_sign_in_via(provider_oidc, admin, extern_uid, additional_info: additional_info)

        expect(page).to have_current_path new_admin_session_path
        expect(page).to have_content('Step-up auth not successful')
      end

      context 'when feature flag :omniauth_step_up_auth_for_admin_mode is disabled' do
        before do
          stub_feature_flags(omniauth_step_up_auth_for_admin_mode: false)
        end

        it 'user enters admin mode successfully' do
          gitlab_enable_admin_mode_sign_in_via(provider_oidc, admin, extern_uid, additional_info: additional_info)

          expect(page).to have_current_path admin_root_path
          expect(page).to have_content('Admin mode enabled')
        end
      end
    end
  end
end
