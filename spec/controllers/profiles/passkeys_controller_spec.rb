# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Profiles::PasskeysController, feature_category: :system_access do
  describe 'GET #new' do
    subject do
      get :new

      response
    end

    it 'returns 200' do
      is_expected.to have_gitlab_http_status(:ok)
    end

    it 'renders new' do
      is_expected.to render_template(:new)
    end
  end
end
