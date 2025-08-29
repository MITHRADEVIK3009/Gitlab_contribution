# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Profiles::PasskeysController, feature_category: :system_access do
  let_it_be(:user) { create(:user) }

  before do
    sign_in(user)
  end

  describe 'GET #new' do
    subject do
      get :new

      response
    end

    context 'when the FF is OFF' do
      before do
        stub_feature_flags(passkeys: false)
      end

      it 'returns not_found' do
        is_expected.to have_gitlab_http_status(:not_found)
      end
    end

    context 'when the FF is ON' do
      before do
        stub_feature_flags(passkeys: true)
      end

      it 'returns 200' do
        is_expected.to have_gitlab_http_status(:ok)
      end

      it 'renders new' do
        is_expected.to render_template(:new)
      end
    end
  end

  describe 'POST #create' do
    let(:client) { WebAuthn::FakeClient.new('http://localhost', encoding: :base64) }
    let(:challenge) { Base64.strict_encode64(SecureRandom.random_bytes(32)) }
    let(:device_response) { client.create(challenge: challenge, user_verified: true).to_json } # rubocop:disable Rails/SaveBang -- This is `create` is not from ActiveRecord
    let(:params) { { device_registration: { name: 'touch id', device_response: device_response } } }

    subject(:request) { post :create, params: params }

    before do
      session[:creation_challenge] = challenge
    end

    context 'when the FF is OFF' do
      before do
        stub_feature_flags(passkeys: false)
      end

      it 'does not create a new passkey and returns status not_found' do
        expect do
          request
        end.not_to change { user.passkeys.count }

        expect(response).to have_gitlab_http_status(:not_found)
      end
    end

    context 'when the FF is ON' do
      before do
        stub_feature_flags(passkeys: true)
      end

      it "creates a new passkey and redirects to profile account" do
        expect do
          request
        end.to change { user.passkeys.count }.by(1)

        expect(response).to redirect_to(profile_account_path)
        expect(flash[:notice]).to match(/Your Passkey was registered!/)
        expect(session[:creation_challenge]).to be_nil
      end

      context "when fails to verify" do
        before do
          session[:creation_challenge] = Base64.strict_encode64('invalid_challenge')
        end

        it "does not create a new passkey and renders new again" do
          expect do
            request
          end.not_to change { user.passkeys.count }

          expect(response).to render_template(:new)
          expect(flash[:notice]).to match(/There was an error creating your Passkey/)
          expect(session[:creation_challenge]).to be_nil
        end
      end
    end
  end

  describe 'DELETE #destroy' do
    let!(:passkey) { create(:passkey, user: user) }

    subject(:request) { delete :destroy, params: { id: passkey.id } }

    context 'when the FF is OFF' do
      before do
        stub_feature_flags(passkeys: false)
      end

      it 'does not destroy the passkey and returns status not_found' do
        expect do
          request
        end.not_to change { user.passkeys.count }

        expect(response).to have_gitlab_http_status(:not_found)
      end
    end

    context 'when the FF is ON' do
      before do
        stub_feature_flags(passkeys: true)
      end

      it 'destroys the passkey and redirects to the profile account page' do
        expect do
          request
        end.to change { user.passkeys.count }.by(-1)

        expect(response).to redirect_to profile_account_path
        expect(flash[:notice]).to match(/Your Passkey was removed/)
      end
    end
  end
end
