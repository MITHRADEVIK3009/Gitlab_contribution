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
  end

  describe '#check_step_up_authentication_succeeded' do
    it_behaves_like 'passing check for step up authentication'

    context 'when omniauth_step_up_auth session is available' do
      using RSpec::Parameterized::TableSyntax

      before do
        session[:omniauth_step_up_auth] =
          { provider: 'openid_connect', step_up_auth_authenticated: step_up_auth_authenticated }
      end

      where(:step_up_auth_authenticated, :expected_examples) do
        true  | 'passing check for step up authentication'
        false | 'redirecting to new_admin_session_path'
      end

      with_them do
        it_behaves_like params[:expected_examples]
      end
    end

    context 'when feature flag :omniauth_step_up_auth_for_admin_mode is disabled' do
      before do
        stub_feature_flags(omniauth_step_up_auth_for_admin_mode: false)
      end

      it_behaves_like 'passing check for step up authentication'
    end
  end
end
