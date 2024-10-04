require 'rails_helper'

RSpec.describe "Passkeys", type: :request do
  describe "GET /new" do
    it "returns http success" do
      get "/passkey/new"
      expect(response).to have_http_status(:success)
    end
  end
end
