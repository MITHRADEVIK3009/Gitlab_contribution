# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Profiles::PasskeysController, feature_category: :system_access do
  let_it_be(:user) { create(:user) }

  before do
    sign_in(user)
  end

  describe 'GET #new' do
    let!(:subject) { get :new }

    it { expect(response).to render_template(:new) }
  end

  describe 'POST #create' do
    let(:client) { WebAuthn::FakeClient.new('http://localhost', encoding: :base64) }
    let(:challenge) { Base64.strict_encode64(SecureRandom.random_bytes(32)) }
    let(:device_response) { client.create(challenge: challenge, user_verified: true).to_json }
    let(:params) { { device_registration: { name: 'touch id', device_response: device_response } } }
    let(:subject) { post :create, params: params }

    before do
      session[:creation_challenge] = challenge
    end

    it "creates a new passkey and redirects to profile account" do
      expect {
        subject
      }.to change { user.passkeys.count }.by(1)

      expect(response).to redirect_to(profile_account_path)
      expect(flash[:notice]).to match(/Your Passkey was registered!/)
      expect(session[:creation_challenge]).to be_nil
    end

    context "when fails to verify" do
      before do
        session[:creation_challenge] = Base64.strict_encode64('invalid_challenge')
      end

      it "does not create a new passkey and renders new again" do
        expect {
          subject
        }.not_to change { user.passkeys.count }

        expect(response).to render_template(:new)
        expect(flash[:notice]).to match(/There was an error creating your Passkey/)
        expect(session[:creation_challenge]).to be_nil
      end
    end
  end

  describe 'DELETE #destroy' do
    let!(:passkey) { create(:passkey, user: user) }

    subject { delete :destroy, params: { id: passkey.id } }

    it 'destroys the passkey and redirects to the profile account page' do
      expect {
        subject
      }.to change { user.passkeys.count }.by(-1)

      expect(response).to redirect_to profile_account_path
      expect(flash[:notice]).to match(/Your Passkey was remove/)
    end
  end
end
