# frozen_string_literal: true

require 'spec_helper'

RSpec.describe API::BulkOperations, feature_category: :team_planning do
  let_it_be(:user) { create(:user) }
  let_it_be(:admin) { create(:admin) }
  let_it_be(:other_user) { create(:user) }
  let_it_be(:bulk_operation) { create(:bulk_operation, user: user) }

  describe 'GET /bulk_operations/:uuid' do
    let(:url) { "/bulk_operations/#{bulk_operation.uuid}" }

    context 'when unauthenticated' do
      it 'returns 401' do
        get api(url)

        expect(response).to have_gitlab_http_status(:unauthorized)
      end
    end

    context 'when authenticated as author' do
      it 'returns the bulk operation' do
        get api(url, user)

        expect(response).to have_gitlab_http_status(:ok)
        expect(json_response['uuid']).to eq(bulk_operation.uuid)
        expect(json_response['operation_type']).to eq(bulk_operation.operation_type)
        expect(json_response['target_resource']).to eq(bulk_operation.target_resource)
        expect(json_response['status']).to eq(bulk_operation.status)
        expect(json_response['notes_count']).to eq(bulk_operation.notes.count)
      end
    end

    context 'when authenticated as admin', :enable_admin_mode do
      it 'returns the bulk operation' do
        get api(url, admin)

        expect(response).to have_gitlab_http_status(:ok)
        expect(json_response['uuid']).to eq(bulk_operation.uuid)
      end
    end

    context 'when authenticated as other user' do
      it 'returns 403' do
        get api(url, other_user)

        expect(response).to have_gitlab_http_status(:forbidden)
      end
    end

    context 'when bulk operation does not exist' do
      it 'returns 404' do
        get api("/bulk_operations/non-existent-uuid", user)

        expect(response).to have_gitlab_http_status(:not_found)
      end
    end
  end
end
