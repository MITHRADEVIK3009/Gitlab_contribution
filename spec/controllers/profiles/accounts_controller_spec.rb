# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Profiles::AccountsController, feature_category: :system_access do
  describe 'DELETE unlink' do
    let(:user) { create(:omniauth_user) }

    before do
      sign_in(user)
    end

    it 'renders 404 if someone tries to unlink a non existent provider' do
      delete :unlink, params: { provider: 'github' }

      expect(response).to have_gitlab_http_status(:not_found)
    end

    describe "saml provider" do
      let(:user) { create(:omniauth_user, provider: 'saml') }

      it "does not allow to unlink connected account" do
        identity = user.identities.last

        delete :unlink, params: { provider: 'saml' }

        expect(response).to have_gitlab_http_status(:found)
        expect(user.reload.identities).to include(identity)
      end
    end

    [:twitter, :facebook, :google_oauth2, :gitlab, :github, :bitbucket, :crowd, :auth0, :dingtalk, :alicloud].each do |provider|
      describe "#{provider} provider" do
        let(:user) { create(:omniauth_user, provider: provider.to_s) }

        it 'allows to unlink connected account' do
          identity = user.identities.last

          delete :unlink, params: { provider: provider.to_s }

          expect(response).to have_gitlab_http_status(:found)
          expect(user.reload.identities).not_to include(identity)
        end
      end
    end

    describe 'atlassian_oauth2 provider' do
      let(:user) { create(:atlassian_user) }

      it 'allows a user to unlink a connected account' do
        expect(user.atlassian_identity).not_to be_nil

        delete :unlink, params: { provider: 'atlassian_oauth2' }

        expect(response).to have_gitlab_http_status(:found)
        expect(user.reload.atlassian_identity).to be_nil
      end
    end
  end

  describe 'Passkeys display' do
    let(:user) { create(:user) }

    render_views

    before do
      sign_in(user)
    end

    context 'when feature flag disabled' do
      before do
        stub_feature_flags(show_account_passkeys: false)
      end

      it 'does not display Passkeys section' do
        get(:show)

        expect(response.body).not_to include('Passkeys')
      end
    end

    context 'when feature flag enabled' do
      let(:user) { create(:user) }

      before do
        stub_feature_flags(show_account_passkeys: true)
      end

      it 'does not display Passkeys section' do
        get(:show)

        expect(response.body).to include('Passkeys')
      end
    end
  end
end
