# frozen_string_literal: true

module API
  class BulkOperations < ::API::Base
    include PaginationParams

    feature_category :team_planning
    urgency :low

    before { authenticate! }

    helpers do
      def find_bulk_operation(uuid)
        bulk_operation = BulkOperation.find_by_uuid(uuid)

        not_found!('Bulk Operation') unless bulk_operation
        forbidden! unless can?(current_user, :read, bulk_operation)

        bulk_operation
      end
    end

    resource :bulk_operations do
      desc 'Get bulk operation details' do
        detail 'This feature was introduced in GitLab 17.1.'
        success code: 200, model: Entities::BulkOperation
        failure [
          { code: 401, message: 'Unauthorized' },
          { code: 403, message: 'Forbidden' },
          { code: 404, message: 'Not found' }
        ]
      end
      params do
        requires :uuid, type: String, desc: 'The UUID of the bulk operation'
      end
      get ':uuid' do
        bulk_operation = find_bulk_operation(params[:uuid])

        present bulk_operation, with: Entities::BulkOperation
      end
    end
  end
end
