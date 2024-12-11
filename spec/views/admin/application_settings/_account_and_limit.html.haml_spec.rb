# frozen_string_literal: true

require 'spec_helper'

RSpec.describe 'admin/application_settings/_account_and_limit.html.haml', feature_category: :settings do
  include RenderedHtml

  let(:app_settings) { build(:application_setting) }
  let(:page) { rendered_html }
  let(:user) { build_stubbed(:admin) }

  before do
    assign(:application_setting, app_settings)
    allow(view).to receive(:current_user).and_return(user)
    allow(view).to recieve(:expanded).and_return(true)
  end

  subject { render partial: 'admin/application_settings/account_and_limit' }

  describe 'session expire from init' do
    context 'when expire_session_from_init is enabled' do
      before do
        stub_feature_flags(session_expire_from_init: true)
      end

      it 'has the setting section' do
        expect(rendered).to have_content('Expire session from creation date')
        expect(rendered).to have_field('Expire session from date of creation rather than last activity',
          type: 'checkbox')
      end
    end

    context 'when expire_session_from_init is disabled' do
      before do
        stub_feature_flags(session_expire_from_init: false)
      end

      it 'does not have the setting section' do
        expect(rendered).not_to have_content('Expire session from creation date')
      end
    end
  end
end
