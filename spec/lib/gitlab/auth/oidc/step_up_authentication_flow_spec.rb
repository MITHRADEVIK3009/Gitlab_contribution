# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Auth::Oidc::StepUpAuthenticationFlow, feature_category: :system_access do
  include ActiveSupport::Testing::TimeHelpers

  let(:session) { { 'omniauth_step_up_auth' => { provider => { scope => { 'state' => 'requested' } } } } }
  let(:provider) { 'openid_connect' }
  let(:scope) { 'admin_mode' }

  subject(:flow) { described_class.new(session: session, provider: provider, scope: scope) }

  describe '#requested?, #succeeded? and #expired' do
    using RSpec::Parameterized::TableSyntax

    let(:expiration_data) { { 'exp_timestamp' => 1.hour.ago.to_i, 'session_expires_at' => 1.hour.ago.iso8601 } }

    # rubocop:disable Layout/LineLength -- Avoid formatting to keep one-line table syntax
    where(:session, :provider, :scope, :expected_requested?, :expected_succeeded?, :expected_expired?) do
      { 'omniauth_step_up_auth' => { 'openid_connect' => { 'admin_mode' => { 'state' => 'requested' } } } }                             | 'openid_connect' | :admin_mode | true  | false | false
      { 'omniauth_step_up_auth' => { 'openid_connect' => { 'admin_mode' => { 'state' => 'succeeded' } } } }                             | 'openid_connect' | :admin_mode | false | true  | false
      { 'omniauth_step_up_auth' => { 'openid_connect' => { 'admin_mode' => { 'state' => 'expired' } } } }                               | 'openid_connect' | :admin_mode | false | false | true
      { 'omniauth_step_up_auth' => { 'openid_connect' => { 'admin_mode' => {} } } }                                                     | 'openid_connect' | :admin_mode | false | false | false
      { 'omniauth_step_up_auth' => { 'openid_connect' => { 'namespace' => { 'state' => 'succeeded' } } } }                              | 'openid_connect' | :admin_mode | false | false | false
      { 'omniauth_step_up_auth' => { 'openid_connect' => { 'namespace' => { 'state' => 'succeeded' } } } }                              | 'openid_connect' | :namespace  | false | true  | false
      { 'omniauth_step_up_auth' => { 'openid_connect' => { 'namespace' => { 'state' => 'expired' } } } }                                | 'openid_connect' | :namespace  | false | false | true
      { 'omniauth_step_up_auth' => { 'openid_connect' => {} } }                                                                         | 'openid_connect' | :admin_mode | false | false | false
      { 'omniauth_step_up_auth' => { 'other_provider' => { 'admin_mode' => { 'state' => 'requested' } } } }                             | 'openid_connect' | :admin_mode | false | false | false
      { 'omniauth_step_up_auth' => { 'other_provider' => { 'admin_mode' => { 'state' => 'succeeded' } } } }                             | 'openid_connect' | :admin_mode | false | false | false
      { 'omniauth_step_up_auth' => { 'other_provider' => { 'admin_mode' => { 'state' => 'expired' } } } }                               | 'openid_connect' | :admin_mode | false | false | false
      { 'omniauth_step_up_auth' => {} }                                                                                                 | 'openid_connect' | :admin_mode | false | false | false
      {}                                                                                                                                | 'openid_connect' | :admin_mode | false | false | false
      nil                                                                                                                               | 'openid_connect' | :admin_mode | false | false | false

      # With expiration
      lazy { { 'omniauth_step_up_auth' => { 'openid_connect' => { 'admin_mode' => { 'state' => 'requested', **expiration_data } } } } } | 'openid_connect' | :admin_mode | true  | false | false
      lazy { { 'omniauth_step_up_auth' => { 'openid_connect' => { 'admin_mode' => { 'state' => 'succeeded', **expiration_data } } } } } | 'openid_connect' | :admin_mode | false | false | true
      lazy { { 'omniauth_step_up_auth' => { 'openid_connect' => { 'namespace' => { 'state' => 'expired', **expiration_data } } } } }    | 'openid_connect' | :namespace  | false | false | true
    end
    # rubocop:enable Layout/LineLength

    with_them do
      it { is_expected.to have_attributes(expired?: expected_expired?) }
      it { is_expected.to have_attributes(requested?: expected_requested?) }
      it { is_expected.to have_attributes(succeeded?: expected_succeeded?) }
    end
  end

  describe '#enabled_by_config?' do
    before do
      allow(::Gitlab::Auth::Oidc::StepUpAuthentication).to receive(:enabled_for_provider?).and_return(true)
    end

    it { is_expected.to be_enabled_by_config }

    context 'when not enabled by config' do
      before do
        allow(::Gitlab::Auth::Oidc::StepUpAuthentication).to receive(:enabled_for_provider?).and_return(false)
      end

      it { is_expected.not_to be_enabled_by_config }
    end
  end

  describe '#evaluate!' do
    let(:oidc_id_token_claims) { { 'claim_1' => 'gold' } }

    subject(:evaluate_flow) { flow.evaluate!(oidc_id_token_claims) }

    context 'when conditions are fulfilled' do
      before do
        allow(::Gitlab::Auth::Oidc::StepUpAuthentication).to receive(:conditions_fulfilled?).and_return(true)
      end

      it 'sets the state to authenticated' do
        expect { evaluate_flow }.to change { flow.succeeded? }.from(false).to(true)
      end
    end

    context 'when conditions are not fulfilled' do
      before do
        allow(::Gitlab::Auth::Oidc::StepUpAuthentication).to receive(:conditions_fulfilled?).and_return(false)
      end

      it 'sets the state to authenticated' do
        expect { evaluate_flow }.not_to change { flow.succeeded? }
      end

      it 'sets the state to rejected' do
        expect { evaluate_flow }.to change { flow.rejected? }.from(false).to(true)
      end
    end
  end

  describe '#request!' do
    let(:session) { { 'omniauth_step_up_auth' => { provider => { scope => { 'state' => 'requested' } } } } }

    it 'does not change the state' do
      expect { flow.request! }.not_to change { flow.requested? }
    end

    context 'when the state is authenticated' do
      let(:session) { { 'omniauth_step_up_auth' => { provider => { scope => { 'state' => 'succeeded' } } } } }

      it 'does not change the state' do
        expect { flow.request! }.to change { flow.requested? }.from(false).to(true)
      end
    end
  end

  describe '#succeed!' do
    let(:current_time) { Time.current }
    let(:exp_timestamp) { current_time.to_i + 30.minutes.to_i }

    around do |example|
      travel_to(current_time) { example.run }
    end

    context 'when oidc_id_token_claims contains exp claim' do
      let(:oidc_id_token_claims) { { 'exp' => exp_timestamp } }

      it 'sets the state to authenticated and includes expiration data' do
        expect { flow.succeed!(oidc_id_token_claims) }.to change { flow.succeeded? }.from(false).to(true)

        session_data = session.dig('omniauth_step_up_auth', provider, scope)
        expect(session_data['exp_timestamp']).to eq(exp_timestamp)
        expect(session_data['session_expires_at']).to eq(Time.at(exp_timestamp).iso8601)
        expect(session_data['clock_skew_allowance']).to eq(5.minutes.to_i)
      end
    end

    context 'when oidc_id_token_claims does not contain exp claim' do
      let(:oidc_id_token_claims_without_exp) { { 'other_claim' => 'value' } }

      it 'sets the state to authenticated without expiration data' do
        expect { flow.succeed!(oidc_id_token_claims_without_exp) }.to change { flow.succeeded? }.from(false).to(true)

        session_data = session.dig('omniauth_step_up_auth', provider, scope)
        expect(session_data.keys).not_to include('exp_timestamp', 'session_expires_at', 'clock_skew_allowance')
      end
    end

    it 'sets the state to authenticated' do
      expect { flow.succeed! }.to change { flow.succeeded? }.from(false).to(true)
    end
  end

  describe '#fail!' do
    it 'sets the state to rejected' do
      expect { flow.fail! }.to change { flow.rejected? }.from(false).to(true)
    end
  end
end
