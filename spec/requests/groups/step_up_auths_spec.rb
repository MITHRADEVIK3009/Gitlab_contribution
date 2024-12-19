# frozen_string_literal: true

require 'spec_helper'

RSpec.describe "Groups::StepUpAuths", type: :request, feature_category: :system_access do
  let_it_be(:group) { create(:group) }
  let_it_be(:user) { create(:user, owner_of: [group]) }

  before do
    sign_in(user)
  end

  describe "GET /new" do
    it "returns http success" do
      get "/groups/#{group.full_path}/-/step_up_auth/new"
      expect(response).to have_gitlab_http_status(:success)
    end
  end
end
