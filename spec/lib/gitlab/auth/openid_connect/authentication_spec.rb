# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Auth::OpenidConnect::Authentication, feature_category: :user_management do
  let(:provider)           { 'openid_connect' }
  let(:login)              { generate(:username) }
  let(:password)           { 'password' }
  let(:oidc_auth)          { described_class.new(provider) }
  let(:user_info)          { { user: login } }

  describe 'login' do
    before do
      allow(Gitlab::Auth::OAuth::Provider).to receive(:enabled?).with(provider).and_return(true)
      allow(oidc_auth).to receive(:user_info_from_authentication).and_return(user_info)
    end

    it "finds the user if authentication is successful" do
      create(:omniauth_user, extern_uid: login, username: login, provider: provider)

      expect(oidc_auth.login(login, password)).to be_truthy
    end

    it "is false if the user does not exist" do
      expect(oidc_auth.login(login, password)).to be_falsey
    end

    it "is false if the authentication fails" do
      allow(oidc_auth).to receive(:user_info_from_authentication).and_return(nil)

      expect(oidc_auth.login(login, password)).to be_falsey
    end

    it "fails when oidc is disabled" do
      allow(Gitlab::Auth::OAuth::Provider).to receive(:enabled?).with('openid_connect').and_return(false)

      expect(oidc_auth.login(login, password)).to be_falsey
    end

    it "fails if no login is supplied" do
      expect(oidc_auth.login('', password)).to be_falsey
    end

    it "fails if no password is supplied" do
      expect(oidc_auth.login(login, '')).to be_falsey
    end
  end
end
